import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_avatars.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/file_types.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/file_storage_repository.dart';
import '../../../data/services/analytics_service.dart';
import '../../../data/services/error_reporter.dart';
import '../../../data/services/file_picker_service.dart';
import '../../auth/auth_error_text.dart';

/// Джерело зображення за посиланням. У тестах підміняється, бо мережа
/// там недоступна.
typedef PhotoImageProvider = ImageProvider Function(String url);

ImageProvider _networkImage(String url) => NetworkImage(url);

/// Відкриває діалог зміни фото профілю (FR-06). Повертає `true`,
/// якщо нове фото збережено.
Future<bool> showChangePhotoDialog(
  BuildContext context, {
  String? currentUrl,
  PhotoImageProvider imageFor = _networkImage,
}) async {
  final changed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        ChangePhotoDialog(currentUrl: currentUrl, imageFor: imageFor),
  );
  return changed ?? false;
}

enum _PreviewStatus { empty, loading, loaded, failed }

/// Вибір фото з набору готових зображень, з файлу на комп'ютері або
/// за власним HTTPS-посиланням з попереднім переглядом. Зберегти можна
/// лише зображення, яке вдалося відкрити. Файл завантажується
/// у сховище (`users/{uid}/avatar.jpg|png`) лише під час збереження.
/// Якщо обрано готове зображення чи посилання, попереднє фото
/// видаляється зі сховища.
class ChangePhotoDialog extends StatefulWidget {
  const ChangePhotoDialog({
    super.key,
    this.currentUrl,
    this.imageFor = _networkImage,
  });

  final String? currentUrl;
  final PhotoImageProvider imageFor;

  @override
  State<ChangePhotoDialog> createState() => _ChangePhotoDialogState();
}

class _ChangePhotoDialogState extends State<ChangePhotoDialog> {
  static const _previewSize = 96.0;
  static const _presetSize = 64.0;

  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();

  var _autovalidateMode = AutovalidateMode.disabled;
  String? _selectedUrl;

  /// Зображення, обране на комп'ютері, і його вміст для попереднього
  /// перегляду до завантаження у сховище.
  PickedFile? _pickedFile;
  Uint8List? _pickedBytes;
  var _status = _PreviewStatus.empty;
  String? _formError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final current = widget.currentUrl;
    if (current == null) return;
    if (!AppAvatars.presets.contains(current)) _urlController.text = current;
    _selectedUrl = current;
    _status = _PreviewStatus.loading;
    _load(current);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _select(String url) {
    setState(() {
      _selectedUrl = url;
      _pickedFile = null;
      _pickedBytes = null;
      _status = _PreviewStatus.loading;
      _formError = null;
    });
    _load(url);
  }

  /// Перевіряє, чи відкривається зображення за посиланням.
  Future<void> _load(String url) async {
    final loaded = await _resolves(widget.imageFor(url));
    if (!mounted || url != _selectedUrl) return;
    setState(() {
      _status = loaded ? _PreviewStatus.loaded : _PreviewStatus.failed;
    });
  }

  static Future<bool> _resolves(ImageProvider image) {
    final completer = Completer<bool>();
    final stream = image.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    void finish(bool loaded) {
      stream.removeListener(listener);
      if (!completer.isCompleted) completer.complete(loaded);
    }

    listener = ImageStreamListener(
      (_, _) => finish(true),
      onError: (_, _) => finish(false),
    );
    stream.addListener(listener);
    return completer.future;
  }

  Future<void> _pickImage() async {
    final file = await context.read<FilePickerService>().pickFile(
      FileTypes.imageTypes.keys,
    );
    if (file == null || !mounted) return;
    final extension = FileTypes.extensionOf(file.name);
    final problem = !FileTypes.imageTypes.containsKey(extension)
        ? AppStrings.photoFileUnsupported
        : file.sizeBytes > FileTypes.maxAvatarBytes
        ? AppStrings.fileTooLarge(file.name, FileTypes.maxAvatarMb)
        : null;
    if (problem != null) {
      setState(() => _formError = problem);
      return;
    }
    final bytes = await file.readBytes();
    if (!mounted) return;
    setState(() {
      _selectedUrl = null;
      _pickedFile = file;
      _pickedBytes = bytes;
      _status = _PreviewStatus.loading;
      _formError = null;
    });
    final loaded = await _resolves(MemoryImage(bytes));
    if (!mounted || _pickedBytes != bytes) return;
    setState(() {
      _status = loaded ? _PreviewStatus.loaded : _PreviewStatus.failed;
      if (!loaded) _formError = AppStrings.photoFileBroken;
    });
  }

  void _previewCustomUrl() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }
    _select(_urlController.text.trim());
  }

  bool get _canSave =>
      _status == _PreviewStatus.loaded &&
      (_pickedBytes != null || _selectedUrl != widget.currentUrl);

  /// Завантажує обране зображення у сховище і повертає посилання.
  /// Параметр `v` змінює посилання після кожної заміни фото, щоб
  /// не показувати старе зображення з кешу.
  Future<String> _uploadPicked(String userId) async {
    final file = _pickedFile!;
    final extension = switch (FileTypes.extensionOf(file.name)) {
      'jpeg' => 'jpg',
      final other => other,
    };
    final path = StoragePaths.avatar(userId, extension);
    final storage = context.read<FileStorageRepository>();
    final errors = context.read<ErrorReporter>();
    final url = await storage.upload(
      path,
      _pickedBytes!,
      contentType: FileTypes.imageTypes[extension]!,
      overwrite: true,
    );
    // Попереднє фото могло мати інше розширення.
    final previous = [
      for (final other in StoragePaths.avatars(userId))
        if (other != path) other,
    ];
    unawaited(
      storage
          .delete(previous)
          .catchError(
            (Object error, StackTrace stack) => errors.recordError(
              error,
              stack,
              reason: 'Storage: avatar delete',
            ),
          ),
    );
    return '$url?v=${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<void> _save() async {
    if (_isSaving || !_canSave) return;
    setState(() {
      _isSaving = true;
      _formError = null;
    });
    final auth = context.read<AuthRepository>();
    final storage = context.read<FileStorageRepository>();
    final userId = auth.currentUser!.id;
    final isUpload = _pickedBytes != null;
    try {
      final url = isUpload ? await _uploadPicked(userId) : _selectedUrl;
      await auth.updatePhotoUrl(url);
      if (!mounted) return;
      if (!isUpload) {
        // Фото зі сховища більше не використовується.
        unawaited(_deleteStoredPhoto(storage, userId));
      }
      final isPreset = AppAvatars.presets.contains(_selectedUrl);
      unawaited(
        context.read<AnalyticsService>().logEvent(
          AnalyticsEvents.profilePhotoChanged,
          {
            AnalyticsEvents.paramSource: isUpload
                ? AnalyticsEvents.sourceUpload
                : isPreset
                ? AnalyticsEvents.sourcePreset
                : AnalyticsEvents.sourceCustom,
          },
        ),
      );
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _formError = e.error.message;
        _isSaving = false;
      });
    } on Exception catch (error, stack) {
      // Помилка сховища: мережа, розмір або тип файлу.
      unawaited(
        context.read<ErrorReporter>().recordError(
          error,
          stack,
          reason: 'Storage: avatar upload',
        ),
      );
      if (!mounted) return;
      setState(() {
        _formError = AppStrings.photoUploadFailed;
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      scrollable: true,
      title: const Text(AppStrings.changePhotoTitle),
      content: SizedBox(
        width: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: _buildPreview(theme)),
            const SizedBox(height: AppSpacing.small),
            Text(
              switch (_status) {
                _PreviewStatus.empty => AppStrings.photoPreviewEmpty,
                _PreviewStatus.loading => AppStrings.photoLoading,
                _PreviewStatus.loaded => AppStrings.photoLoaded,
                _PreviewStatus.failed => AppStrings.photoLoadFailed,
              },
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: _status == _PreviewStatus.failed
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.large),
            Text(AppStrings.presetPhotos, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.small),
            // Проміжок підібрано так, щоб у діалозі було два ряди по чотири.
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.xLarge,
              runSpacing: AppSpacing.medium,
              children: [
                for (final (index, url) in AppAvatars.presets.indexed)
                  _PresetTile(
                    image: widget.imageFor(url),
                    label: AppStrings.presetPhotoLabel(index + 1),
                    size: _presetSize,
                    isSelected: url == _selectedUrl,
                    onTap: () => _select(url),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.large),
            Text(
              AppStrings.photoFromComputer,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.small),
            Row(
              children: [
                AppButton(
                  label: AppStrings.choosePhotoFile,
                  icon: Icons.upload_file,
                  variant: AppButtonVariant.secondary,
                  onPressed: _isSaving ? null : _pickImage,
                ),
                const SizedBox(width: AppSpacing.medium),
                Expanded(
                  child: Text(
                    _pickedFile?.name ?? AppStrings.photoFileHint,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.large),
            Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: AppTextField(
                label: AppStrings.customPhotoUrl,
                hint: AppStrings.photoUrlHint,
                controller: _urlController,
                prefixIcon: Icons.link,
                validator: Validators.photoUrl,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => _previewCustomUrl(),
                trailing: IconButton(
                  tooltip: AppStrings.previewPhoto,
                  onPressed: _previewCustomUrl,
                  icon: const Icon(Icons.visibility_outlined, size: 20),
                ),
              ),
            ),
            if (_formError != null) ...[
              const SizedBox(height: AppSpacing.medium),
              StatusBanner(message: _formError!),
            ],
          ],
        ),
      ),
      actions: [
        AppButton(
          label: AppStrings.cancel,
          variant: AppButtonVariant.text,
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: AppStrings.save,
          onPressed: _canSave ? _save : null,
          isLoading: _isSaving,
        ),
      ],
    );
  }

  Widget _buildPreview(ThemeData theme) {
    final colors = theme.colorScheme;
    final url = _selectedUrl;
    final bytes = _pickedBytes;
    final Widget content = switch (_status) {
      _PreviewStatus.loaded when bytes != null => CircleAvatar(
        radius: _previewSize / 2,
        backgroundImage: MemoryImage(bytes),
      ),
      _PreviewStatus.loaded when url != null => CircleAvatar(
        radius: _previewSize / 2,
        backgroundImage: widget.imageFor(url),
        onBackgroundImageError: (_, _) {},
      ),
      _PreviewStatus.loading => const CircularProgressIndicator(),
      _PreviewStatus.failed => Icon(
        Icons.broken_image_outlined,
        size: 40,
        color: colors.error,
      ),
      _ => Icon(Icons.person_outline, size: 40, color: colors.onSurfaceVariant),
    };

    return Container(
      width: _previewSize,
      height: _previewSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: content,
    );
  }
}

/// Готове зображення в сітці; обране виділяється рамкою.
class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.image,
    required this.label,
    required this.size,
    required this.isSelected,
    required this.onTap,
  });

  final ImageProvider image;
  final String label;
  final double size;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? colors.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: CircleAvatar(
            radius: size / 2,
            backgroundColor: colors.surfaceContainerHighest,
            backgroundImage: image,
            onBackgroundImageError: (_, _) {},
          ),
        ),
      ),
    );
  }
}

/// Видаляє фото профілю зі сховища, якщо воно там є. Невидалений файл
/// лише займає місце, тож помилка тільки реєструється.
Future<void> deleteStoredPhoto(BuildContext context, String userId) =>
    _deleteStoredPhoto(
      context.read<FileStorageRepository>(),
      userId,
      context.read<ErrorReporter>(),
    );

Future<void> _deleteStoredPhoto(
  FileStorageRepository storage,
  String userId, [
  ErrorReporter? errors,
]) async {
  try {
    await storage.delete(StoragePaths.avatars(userId));
  } on Exception catch (error, stack) {
    await errors?.recordError(error, stack, reason: 'Storage: avatar delete');
  }
}
