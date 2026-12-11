import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/file_size.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/study_material_tile.dart';
import '../../data/models/study_material.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/file_storage_repository.dart';
import '../../data/services/error_reporter.dart';
import '../../data/services/file_picker_service.dart';
import '../shell/catalog_controller.dart';
import 'attachments_controller.dart';
import 'material_detail_screen.dart';

/// Вибір користувача в діалозі незбережених змін.
enum _UnsavedChoice { save, discard, cancel }

/// Створення та редагування матеріалу S8 (FR-17, FR-19): тип, заголовок,
/// дисципліна й тема, вміст відповідно до типу і теги. Файли
/// завантажуються у хмарне сховище через [AttachmentsController].
class MaterialFormScreen extends StatefulWidget {
  /// Редагування [material] або створення нового матеріалу, за потреби
  /// одразу в темі [topicId].
  const MaterialFormScreen({super.key, this.material, this.topicId});

  final StudyMaterial? material;
  final String? topicId;

  @override
  State<MaterialFormScreen> createState() => _MaterialFormScreenState();
}

class _MaterialFormScreenState extends State<MaterialFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final StudyMaterial? _initial = widget.material;
  late StudyMaterialType _type = _initial?.type ?? StudyMaterialType.note;
  late final _titleController = TextEditingController(text: _initial?.title);
  late final _contentController = TextEditingController(
    text: _initial?.content,
  );
  late final _urlController = TextEditingController(text: _initial?.url);
  late final _descriptionController = TextEditingController(
    text: _initial?.linkDescription,
  );
  late final _tagsController = TextEditingController(
    text: _initial?.tags.join(', '),
  );
  late final String _materialId;
  late final AttachmentsController _attachments;
  String? _disciplineId;
  String? _topicId;
  String? _filesError;
  var _autovalidateMode = AutovalidateMode.disabled;

  /// Чи змінював користувач форму після відкриття.
  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    final catalog = context.read<CatalogController>();
    final snapshot = catalog.snapshot;
    // Id нового матеріалу потрібен ще до збереження: він входить
    // у шлях файлів у сховищі.
    _materialId = _initial?.id ?? catalog.newId('m');
    _attachments = AttachmentsController(
      storage: context.read<FileStorageRepository>(),
      picker: context.read<FilePickerService>(),
      userId: context.read<AuthRepository>().currentUser!.id,
      materialId: _materialId,
      initial: _initial?.files ?? const [],
      errors: context.read<ErrorReporter>(),
    );
    final topic = snapshot.topic(_initial?.topicId ?? widget.topicId ?? '');
    _topicId = topic?.id;
    _disciplineId = topic?.disciplineId ?? snapshot.disciplines.firstOrNull?.id;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _urlController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    // Файли, завантажені у формі без збереження, видаляються зі сховища.
    unawaited(_attachments.discard());
    _attachments.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_isDirty) setState(() => _isDirty = true);
  }

  static String? _validateTitle(String? value) {
    final title = value?.trim() ?? '';
    if (title.isEmpty) return AppStrings.titleRequired;
    if (title.length > StudyMaterial.maxTitleLength) {
      return AppStrings.titleTooLong(StudyMaterial.maxTitleLength);
    }
    return null;
  }

  Future<void> _addFiles() async {
    if (!_attachments.canAddMore) return;
    final picked = await _attachments.pickAndUpload();
    if (!picked || !mounted) return;
    setState(() {
      _filesError = null;
      _isDirty = true;
    });
  }

  void _removeFile(Attachment file) {
    _attachments.remove(file);
    setState(() => _isDirty = true);
  }

  /// Перевіряє форму і зберігає матеріал. Повертає його id або `null`,
  /// якщо форма містить помилки.
  String? _save() {
    final isFile = _type == StudyMaterialType.file;
    if (isFile && _attachments.isUploading) {
      showAppSnackBar(context, AppStrings.waitForUploads);
      return null;
    }
    final isValid = _formKey.currentState!.validate();
    final filesError = isFile && _attachments.files.isEmpty
        ? AppStrings.filesRequired
        : null;
    setState(() {
      _filesError = filesError;
      _autovalidateMode = AutovalidateMode.onUserInteraction;
    });
    if (!isValid || filesError != null) return null;

    final catalog = context.read<CatalogController>();
    final now = DateTime.now();
    final material = StudyMaterial(
      id: _materialId,
      disciplineId: _disciplineId!,
      topicId: _topicId!,
      type: _type,
      title: _titleController.text.trim(),
      content: _type == StudyMaterialType.note ? _contentController.text : '',
      url: _type == StudyMaterialType.link ? _urlController.text.trim() : '',
      linkDescription: _type == StudyMaterialType.link
          ? _descriptionController.text.trim()
          : '',
      files: isFile ? _attachments.files : const [],
      tags: [
        for (final tag in _tagsController.text.split(','))
          if (tag.trim().isNotEmpty) tag.trim(),
      ],
      createdAt: _initial?.createdAt ?? now,
      updatedAt: now,
      lastOpenedAt: _initial?.lastOpenedAt,
      isFavorite: _initial?.isFavorite ?? false,
    );
    catalog.saveMaterial(material);
    unawaited(_attachments.commit(keepFiles: isFile));
    _isDirty = false;
    return material.id;
  }

  void _saveAndClose() {
    final id = _save();
    if (id == null) return;
    final navigator = Navigator.of(context);
    if (_initial != null) {
      navigator.pop();
    } else {
      // Після створення відкривається перегляд нового матеріалу (FR-17).
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => MaterialDetailScreen(materialId: id),
        ),
      );
    }
  }

  /// Діалог «Зберегти / Не зберігати / Скасувати» при закритті форми
  /// з незбереженими змінами (FR-17).
  Future<void> _confirmLeave() async {
    final choice = await showDialog<_UnsavedChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.unsavedChangesTitle),
        content: const Text(AppStrings.unsavedChangesMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_UnsavedChoice.cancel),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(_UnsavedChoice.discard),
            child: const Text(AppStrings.dontSave),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_UnsavedChoice.save),
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _UnsavedChoice.save:
        _saveAndClose();
      case _UnsavedChoice.discard:
        setState(() => _isDirty = false);
        Navigator.of(context).pop();
      case _UnsavedChoice.cancel || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = context.watch<CatalogController>().snapshot;
    final topics = _disciplineId == null
        ? const []
        : snapshot.topicsOf(_disciplineId!);

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyS, meta: true):
              _saveAndClose,
        },
        child: Focus(
          autofocus: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                title: _initial == null
                    ? AppStrings.newMaterial
                    : AppStrings.editMaterial,
                onBack: () =>
                    _isDirty ? _confirmLeave() : Navigator.of(context).pop(),
                actions: [
                  AppButton(label: AppStrings.save, onPressed: _saveAndClose),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.large),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: _autovalidateMode,
                        onChanged: _markDirty,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SegmentedButton<StudyMaterialType>(
                              segments: [
                                for (final type in StudyMaterialType.values)
                                  ButtonSegment(
                                    value: type,
                                    icon: Icon(type.icon),
                                    label: Text(type.label),
                                  ),
                              ],
                              selected: {_type},
                              onSelectionChanged: (selection) => setState(() {
                                _type = selection.single;
                                _filesError = null;
                                _isDirty = true;
                              }),
                            ),
                            const SizedBox(height: AppSpacing.large),
                            AppTextField(
                              label: AppStrings.materialTitleLabel,
                              controller: _titleController,
                              prefixIcon: Icons.title,
                              validator: _validateTitle,
                              autofocus: _initial == null,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: AppSpacing.medium),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _disciplineId,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: AppStrings.disciplineLabel,
                                    ),
                                    items: [
                                      for (final d in snapshot.disciplines)
                                        DropdownMenuItem(
                                          value: d.id,
                                          child: Text(
                                            d.title,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                    ],
                                    onChanged: (id) => setState(() {
                                      _disciplineId = id;
                                      _topicId = null;
                                    }),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.medium),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    // Новий ключ скидає вибір при зміні дисципліни.
                                    key: ValueKey(_disciplineId),
                                    initialValue: _topicId,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: AppStrings.topicLabel,
                                    ),
                                    validator: (id) => id == null
                                        ? AppStrings.chooseTopic
                                        : null,
                                    items: [
                                      for (final t in topics)
                                        DropdownMenuItem(
                                          value: t.id,
                                          child: Text(
                                            t.title,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                    ],
                                    onChanged: (id) =>
                                        setState(() => _topicId = id),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.large),
                            ..._buildContentFields(),
                            const SizedBox(height: AppSpacing.large),
                            AppTextField(
                              label: AppStrings.tagsLabel,
                              hint: AppStrings.tagsHint,
                              controller: _tagsController,
                              prefixIcon: Icons.tag,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Поле вмісту відповідно до типу матеріалу.
  List<Widget> _buildContentFields() {
    switch (_type) {
      case StudyMaterialType.note:
        return [
          TextFormField(
            controller: _contentController,
            minLines: 10,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            decoration: const InputDecoration(
              labelText: AppStrings.noteContentLabel,
              alignLabelWithHint: true,
            ),
          ),
        ];
      case StudyMaterialType.link:
        return [
          AppTextField(
            label: AppStrings.urlLabel,
            hint: AppStrings.urlHint,
            controller: _urlController,
            prefixIcon: Icons.link,
            validator: Validators.url,
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: AppSpacing.medium),
          AppTextField(
            label: AppStrings.linkDescriptionLabel,
            controller: _descriptionController,
            prefixIcon: Icons.notes,
          ),
        ];
      case StudyMaterialType.file:
        return [
          ChangeNotifierProvider<AttachmentsController>.value(
            value: _attachments,
            child: _AttachmentsCard(
              error: _filesError,
              onAdd: _addFiles,
              onRemove: _removeFile,
            ),
          ),
        ];
    }
  }
}

/// Файли матеріалу у формі: збережені, ті, що завантажуються,
/// і повідомлення про відхилені файли.
class _AttachmentsCard extends StatelessWidget {
  const _AttachmentsCard({
    required this.error,
    required this.onAdd,
    required this.onRemove,
  });

  /// Помилка перевірки форми: файлів немає.
  final String? error;
  final VoidCallback onAdd;
  final ValueChanged<Attachment> onRemove;

  @override
  Widget build(BuildContext context) {
    final attachments = context.watch<AttachmentsController>();
    final theme = Theme.of(context);
    final errorStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.error,
    );

    return SectionCard(
      title: AppStrings.filesLabel,
      trailing: AppButton(
        label: AppStrings.addFiles,
        icon: Icons.upload_file,
        variant: AppButtonVariant.secondary,
        onPressed: attachments.canAddMore ? onAdd : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.allowedFileTypes,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          for (final file in attachments.files)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                file.isUploaded
                    ? Icons.cloud_done_outlined
                    : Icons.insert_drive_file_outlined,
              ),
              title: Text(file.name),
              subtitle: Text(
                '${file.extension} · ${formatFileSize(file.sizeBytes)}',
              ),
              trailing: IconButton(
                tooltip: AppStrings.removeFile,
                onPressed: () => onRemove(file),
                icon: const Icon(Icons.close),
              ),
            ),
          for (final upload in attachments.uploads)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              title: Text(upload.name),
              subtitle: Text(
                '${formatFileSize(upload.sizeBytes)} · '
                '${AppStrings.fileUploading}',
              ),
            ),
          if (attachments.message != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.small),
              child: Text(attachments.message!, style: errorStyle),
            ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.small),
              child: Text(error!, style: errorStyle),
            ),
        ],
      ),
    );
  }
}
