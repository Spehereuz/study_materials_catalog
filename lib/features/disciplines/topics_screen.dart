import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/discipline_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/tinted_icon.dart';
import '../../data/models/discipline.dart';
import '../shell/catalog_controller.dart';
import 'materials_screen.dart';
import 'widgets/topic_form_dialog.dart';

enum _TopicAction { edit, delete }

/// Теми дисципліни S6 (FR-12–FR-14): упорядкований список, зміна
/// порядку перетягуванням, створення, редагування й видалення тем.
class TopicsScreen extends StatelessWidget {
  const TopicsScreen({super.key, required this.disciplineId});

  final String disciplineId;

  Future<void> _delete(BuildContext context, Topic topic) async {
    final catalog = context.read<CatalogController>();
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.delete_outline,
      title: AppStrings.deleteTopicTitle,
      message: AppStrings.deleteTopicMessage(
        topic.title,
        catalog.snapshot.materialsOfTopic(topic.id).length,
      ),
      confirmLabel: AppStrings.delete,
    );
    if (!confirmed || !context.mounted) return;
    catalog.deleteTopic(topic.id);
    showAppSnackBar(context, AppStrings.deleted);
  }

  void _open(BuildContext context, Topic topic) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MaterialsScreen(topicId: topic.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>();
    final snapshot = catalog.snapshot;
    final discipline = snapshot.discipline(disciplineId);
    // Дисципліну могли видалити, поки екран був відкритий.
    if (discipline == null) return const SizedBox.shrink();
    final topics = snapshot.topicsOf(disciplineId);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: discipline.title,
          onBack: () => Navigator.of(context).pop(),
          actions: [
            AppButton(
              label: AppStrings.newTopic,
              icon: Icons.add,
              onPressed: () =>
                  showTopicFormDialog(context, disciplineId: disciplineId),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.large,
            AppSpacing.large,
            AppSpacing.large,
            AppSpacing.small,
          ),
          child: Row(
            children: [
              TintedIcon(
                icon: discipline.icon.data,
                accent: discipline.accent,
                size: 48,
              ),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${discipline.teacher} · '
                      '${AppStrings.semester(discipline.semester)}',
                      style: theme.textTheme.bodyLarge,
                    ),
                    Text(
                      '${AppStrings.topicsCount(topics.length)}, '
                      '${AppStrings.materialsCount(snapshot.materialCountOf(disciplineId))}'
                      ' · ${AppStrings.reorderHint}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: topics.isEmpty
              ? const EmptyState(
                  icon: Icons.topic_outlined,
                  title: AppStrings.noTopicsTitle,
                  message: AppStrings.noTopicsMessage,
                )
              // Зміна порядку перетягуванням (FR-12).
              : ReorderableListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.large,
                    vertical: AppSpacing.small,
                  ),
                  buildDefaultDragHandles: false,
                  itemCount: topics.length,
                  onReorderItem: (oldIndex, newIndex) =>
                      catalog.reorderTopics(disciplineId, oldIndex, newIndex),
                  itemBuilder: (context, index) {
                    final topic = topics[index];
                    final count = snapshot.materialsOfTopic(topic.id).length;
                    return Card(
                      key: ValueKey(topic.id),
                      margin: const EdgeInsets.only(bottom: AppSpacing.small),
                      child: ListTile(
                        leading: ReorderableDragStartListener(
                          index: index,
                          child: const Icon(Icons.drag_indicator),
                        ),
                        title: Text(topic.title),
                        subtitle: topic.description.isEmpty
                            ? null
                            : Text(topic.description),
                        onTap: () => _open(context, topic),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppStrings.materialsCount(count),
                              style: theme.textTheme.bodySmall,
                            ),
                            PopupMenuButton<_TopicAction>(
                              tooltip: AppStrings.edit,
                              onSelected: (action) => switch (action) {
                                _TopicAction.edit => showTopicFormDialog(
                                  context,
                                  disciplineId: disciplineId,
                                  topic: topic,
                                ),
                                _TopicAction.delete => _delete(context, topic),
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: _TopicAction.edit,
                                  child: Text(AppStrings.edit),
                                ),
                                PopupMenuItem(
                                  value: _TopicAction.delete,
                                  child: Text(AppStrings.delete),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
