import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_avatars.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/analytics_service.dart';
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

/// Вибір фото з набору готових зображень або за власним HTTPS-посиланням
/// з попереднім переглядом. Зберегти можна лише зображення, яке вдалося
/// завантажити.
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

  void _previewCustomUrl() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }
    _select(_urlController.text.trim());
  }

  bool get _canSave =>
      _status == _PreviewStatus.loaded && _selectedUrl != widget.currentUrl;

  Future<void> _save() async {
    if (_isSaving || !_canSave) return;
    setState(() {
      _isSaving = true;
      _formError = null;
    });
    try {
      await context.read<AuthRepository>().updatePhotoUrl(_selectedUrl);
      if (!mounted) return;
      final isPreset = AppAvatars.presets.contains(_selectedUrl);
      unawaited(
        context.read<AnalyticsService>().logEvent(
          AnalyticsEvents.profilePhotoChanged,
          {
            AnalyticsEvents.paramSource: isPreset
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
    final Widget content = switch (_status) {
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
