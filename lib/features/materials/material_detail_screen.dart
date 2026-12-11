import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/file_size.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/info_chip.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/study_material_tile.dart';
import '../../core/widgets/tinted_icon.dart';
import '../../data/models/study_material.dart';
import '../../data/services/link_opener.dart';
import '../shell/catalog_controller.dart';
import 'material_form_screen.dart';
import 'widgets/markdown_text.dart';

/// Перегляд матеріалу (FR-16): заголовок, шлях «Дисципліна › Тема», теги,
/// дати і вміст залежно від типу — конспект, посилання або файли.
class MaterialDetailScreen extends StatefulWidget {
  const MaterialDetailScreen({super.key, required this.materialId});

  final String materialId;

  @override
  State<MaterialDetailScreen> createState() => _MaterialDetailScreenState();
}

class _MaterialDetailScreenState extends State<MaterialDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Після першого кадру, щоб не змінювати каталог під час побудови.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CatalogController>().markOpened(widget.materialId);
      }
    });
  }

  void _edit(StudyMaterial material) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MaterialFormScreen(material: material),
      ),
    );
  }

  Future<void> _delete(StudyMaterial material) async {
    final catalog = context.read<CatalogController>();
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.delete_outline,
      title: AppStrings.deleteMaterialTitle,
      message: AppStrings.deleteMaterialMessage(material.title),
      confirmLabel: AppStrings.delete,
    );
    if (!confirmed || !mounted) return;
    Navigator.of(context).pop();
    catalog.deleteMaterial(material.id);
  }

  Future<void> _open(Uri uri) async {
    final opened = await context.read<LinkOpener>().open(uri);
    if (!opened && mounted) {
      showAppSnackBar(context, AppStrings.openLinkFailed);
    }
  }

  /// Відкриває файл зі сховища в застосунку за замовчуванням, а для
  /// збереження ([download]) просить сервер віддати його як вкладення
  /// з оригінальною назвою, і браузер зберігає файл у «Завантаження».
  void _openFile(Attachment file, {bool download = false}) {
    if (!file.isUploaded) {
      showAppSnackBar(context, AppStrings.demoFileUnavailable);
      return;
    }
    final uri = Uri.parse(file.url);
    _open(
      download
          ? uri.replace(
              queryParameters: {...uri.queryParameters, 'download': file.name},
            )
          : uri,
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>();
    final snapshot = catalog.snapshot;
    final material = snapshot.material(widget.materialId);
    if (material == null) return const SizedBox.shrink();
    final discipline = snapshot.disciplineOf(material);
    final topic = snapshot.topicOf(material);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: material.title,
          onBack: () => Navigator.of(context).pop(),
          actions: [
            IconButton(
              tooltip: material.isFavorite
                  ? AppStrings.removeFromFavorites
                  : AppStrings.addToFavorites,
              isSelected: material.isFavorite,
              onPressed: () =>
                  catalog.setFavorite(material.id, value: !material.isFavorite),
              icon: const Icon(Icons.star_border),
              selectedIcon: const Icon(Icons.star, color: AppColors.favorite),
            ),
            AppButton(
              label: AppStrings.edit,
              icon: Icons.edit_outlined,
              variant: AppButtonVariant.secondary,
              onPressed: () => _edit(material),
            ),
            IconButton(
              tooltip: AppStrings.delete,
              onPressed: () => _delete(material),
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
            ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        TintedIcon(
                          icon: material.type.icon,
                          accent: material.type.accent,
                        ),
                        const SizedBox(width: AppSpacing.normal),
                        if (discipline != null && topic != null)
                          Expanded(
                            child: Text(
                              AppStrings.materialPath(
                                discipline.title,
                                topic.title,
                              ),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: muted,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.small),
                    Text(
                      AppStrings.createdUpdated(
                        DateFormatter.full(material.createdAt),
                        DateFormatter.relative(material.updatedAt),
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                    if (material.tags.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.normal),
                      Wrap(
                        spacing: AppSpacing.small,
                        runSpacing: AppSpacing.small,
                        children: [
                          for (final tag in material.tags)
                            InfoChip(icon: Icons.tag, label: tag),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.large),
                    switch (material.type) {
                      StudyMaterialType.note => SectionCard(
                        child: MarkdownText(material.content),
                      ),
                      StudyMaterialType.link => _LinkContent(
                        material: material,
                        onOpen: () => _open(Uri.parse(material.url)),
                      ),
                      StudyMaterialType.file => _FilesContent(
                        files: material.files,
                        onOpen: _openFile,
                        onDownload: (file) => _openFile(file, download: true),
                      ),
                    },
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LinkContent extends StatelessWidget {
  const _LinkContent({required this.material, required this.onOpen});

  final StudyMaterial material;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SectionCard(
      title: AppStrings.urlLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            material.url,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          if (material.linkDescription.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.small),
            Text(material.linkDescription, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: AppSpacing.medium),
          AppButton(
            label: AppStrings.openInBrowser,
            icon: Icons.open_in_new,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

/// Список файлів матеріалу з назвою, типом і розміром (FR-16).
class _FilesContent extends StatelessWidget {
  const _FilesContent({
    required this.files,
    required this.onOpen,
    required this.onDownload,
  });

  final List<Attachment> files;
  final ValueChanged<Attachment> onOpen;
  final ValueChanged<Attachment> onDownload;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: AppStrings.filesLabel,
      child: Column(
        children: [
          for (final file in files)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.insert_drive_file_outlined),
              title: Text(file.name),
              subtitle: Text(
                '${file.extension} · ${formatFileSize(file.sizeBytes)}',
              ),
              trailing: Wrap(
                spacing: AppSpacing.tiny,
                children: [
                  IconButton(
                    tooltip: AppStrings.openFile,
                    onPressed: () => onOpen(file),
                    icon: const Icon(Icons.open_in_new),
                  ),
                  IconButton(
                    tooltip: AppStrings.saveFile,
                    onPressed: () => onDownload(file),
                    icon: const Icon(Icons.download_outlined),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
