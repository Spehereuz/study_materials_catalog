import 'package:flutter/material.dart';

import '../../data/models/discipline.dart';
import '../constants/app_spacing.dart';
import '../constants/app_strings.dart';
import 'tinted_icon.dart';

extension DisciplineIconUi on DisciplineIcon {
  IconData get data => switch (this) {
    DisciplineIcon.code => Icons.code,
    DisciplineIcon.database => Icons.storage_outlined,
    DisciplineIcon.requirements => Icons.assignment_outlined,
    DisciplineIcon.terminal => Icons.terminal,
    DisciplineIcon.diagram => Icons.account_tree_outlined,
    DisciplineIcon.language => Icons.translate,
  };
}

/// Картка дисципліни: іконка, назва, кількість тем і матеріалів (FR-08),
/// за потреби — викладач і семестр та меню дій (FR-09).
class DisciplineCard extends StatelessWidget {
  const DisciplineCard({
    super.key,
    required this.discipline,
    required this.topicCount,
    required this.materialCount,
    this.subtitle,
    this.menu,
    this.onTap,
  });

  final Discipline discipline;
  final int topicCount;
  final int materialCount;

  /// Додатковий рядок під назвою, наприклад «Іваненко О. П. · 5 семестр».
  final String? subtitle;

  /// Кнопка меню в правому верхньому куті.
  final Widget? menu;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TintedIcon(
                    icon: discipline.icon.data,
                    accent: discipline.accent,
                    size: 40,
                  ),
                  const Spacer(),
                  ?menu,
                ],
              ),
              const SizedBox(height: AppSpacing.large),
              Text(
                discipline.title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle case final text?)
                Text(
                  text,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: AppSpacing.tiny),
              Text(
                '${AppStrings.topicsCount(topicCount)}, '
                '${AppStrings.materialsCount(materialCount)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
