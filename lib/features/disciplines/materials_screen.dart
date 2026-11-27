import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/study_material_tile.dart';
import '../../data/models/study_material.dart';
import '../materials/material_detail_screen.dart';
import '../materials/material_filters.dart';
import '../materials/material_form_screen.dart';
import '../shell/catalog_controller.dart';

/// Матеріали теми S7 (FR-15): список із фільтром за типом і сортуванням.
class MaterialsScreen extends StatefulWidget {
  const MaterialsScreen({super.key, required this.topicId});

  final String topicId;

  @override
  State<MaterialsScreen> createState() => _MaterialsScreenState();
}

class _MaterialsScreenState extends State<MaterialsScreen> {
  var _filter = MaterialFilter.all;
  var _sort = MaterialSort.updated;

  void _open(StudyMaterial material) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MaterialDetailScreen(materialId: material.id),
      ),
    );
  }

  void _create() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MaterialFormScreen(topicId: widget.topicId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>();
    final snapshot = catalog.snapshot;
    final topic = snapshot.topic(widget.topicId);
    if (topic == null) return const SizedBox.shrink();
    final discipline = snapshot.discipline(topic.disciplineId);
    final all = snapshot.materialsOfTopic(topic.id);
    final materials = _sort.apply(all.where(_filter.matches));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: topic.title,
          onBack: () => Navigator.of(context).pop(),
          actions: [
            AppButton(
              label: AppStrings.newMaterial,
              icon: Icons.add,
              onPressed: _create,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.large,
            AppSpacing.medium,
            AppSpacing.large,
            AppSpacing.small,
          ),
          child: Wrap(
            spacing: AppSpacing.medium,
            runSpacing: AppSpacing.small,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (discipline != null)
                Text(
                  AppStrings.materialPath(discipline.title, topic.title),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              SegmentedButton<MaterialFilter>(
                showSelectedIcon: false,
                segments: [
                  for (final filter in MaterialFilter.values)
                    ButtonSegment(value: filter, label: Text(filter.label)),
                ],
                selected: {_filter},
                onSelectionChanged: (selection) =>
                    setState(() => _filter = selection.single),
              ),
              DropdownButton<MaterialSort>(
                value: _sort,
                underline: const SizedBox.shrink(),
                items: [
                  for (final sort in MaterialSort.values)
                    DropdownMenuItem(value: sort, child: Text(sort.label)),
                ],
                onChanged: (sort) => setState(() => _sort = sort!),
              ),
            ],
          ),
        ),
        Expanded(
          child: materials.isEmpty
              ? EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: AppStrings.noMaterialsTitle,
                  message: all.isEmpty
                      ? AppStrings.noMaterialsMessage
                      : AppStrings.noFilteredMaterials,
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.large,
                    vertical: AppSpacing.small,
                  ),
                  itemCount: materials.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final material = materials[index];
                    return StudyMaterialTile(
                      material: material,
                      subtitle: material.tags.isEmpty
                          ? material.type.label
                          : material.tags.map((tag) => '#$tag').join(' '),
                      dateText: DateFormatter.relative(material.updatedAt),
                      onTap: () => _open(material),
                      onFavoriteChanged: (value) =>
                          catalog.setFavorite(material.id, value: value),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
