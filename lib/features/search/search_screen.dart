import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/study_material_tile.dart';
import '../../data/models/catalog_snapshot.dart';
import '../../data/models/study_material.dart';
import '../materials/material_detail_screen.dart';
import '../materials/material_filters.dart';
import '../shell/catalog_controller.dart';

/// Пошук матеріалів S9 (FR-21): результати оновлюються під час введення,
/// фільтри — тип, дисципліна, тег і «Лише обране». Область прокручування
/// побудована на CustomScrollView: фільтри і список результатів — окремі
/// slivers.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController();

  // Запит і фільтри — ефемерний стан цього екрана.
  var _filter = MaterialFilter.all;
  String? _disciplineId;
  String? _tag;
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  List<StudyMaterial> _search(CatalogSnapshot snapshot) {
    final query = _queryController.text.trim().toLowerCase();
    bool matchesQuery(StudyMaterial m) =>
        query.isEmpty ||
        m.title.toLowerCase().contains(query) ||
        m.tags.any((tag) => tag.toLowerCase().contains(query)) ||
        m.content.toLowerCase().contains(query);

    final results = snapshot.materials.where(
      (m) =>
          matchesQuery(m) &&
          _filter.matches(m) &&
          (_disciplineId == null || m.disciplineId == _disciplineId) &&
          (_tag == null || m.tags.contains(_tag)) &&
          (!_favoritesOnly || m.isFavorite),
    );
    return MaterialSort.updated.apply(results);
  }

  void _open(StudyMaterial material) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MaterialDetailScreen(materialId: material.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>();
    final snapshot = catalog.snapshot;
    final results = _search(snapshot);
    final tags = {for (final m in snapshot.materials) ...m.tags}.toList()
      ..sort();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(title: AppStrings.navSearch),
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.large,
                  AppSpacing.large,
                  AppSpacing.large,
                  AppSpacing.small,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _queryController,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: AppStrings.searchFieldHint,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _queryController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: AppStrings.cancel,
                                  onPressed: () =>
                                      setState(_queryController.clear),
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      Wrap(
                        spacing: AppSpacing.medium,
                        runSpacing: AppSpacing.small,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SegmentedButton<MaterialFilter>(
                            showSelectedIcon: false,
                            segments: [
                              for (final filter in MaterialFilter.values)
                                ButtonSegment(
                                  value: filter,
                                  label: Text(filter.label),
                                ),
                            ],
                            selected: {_filter},
                            onSelectionChanged: (selection) =>
                                setState(() => _filter = selection.single),
                          ),
                          // Довгі назви дисциплін обрізаються, щоб список
                          // уміщався у вузькому вікні.
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 280),
                            child: DropdownButton<String?>(
                              value: _disciplineId,
                              isExpanded: true,
                              underline: const SizedBox.shrink(),
                              items: [
                                const DropdownMenuItem(
                                  child: Text(AppStrings.allDisciplinesFilter),
                                ),
                                for (final d in snapshot.disciplines)
                                  DropdownMenuItem(
                                    value: d.id,
                                    child: Text(
                                      d.title,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: (id) =>
                                  setState(() => _disciplineId = id),
                            ),
                          ),
                          DropdownButton<String?>(
                            value: _tag,
                            underline: const SizedBox.shrink(),
                            items: [
                              const DropdownMenuItem(
                                child: Text(AppStrings.anyTag),
                              ),
                              for (final tag in tags)
                                DropdownMenuItem(
                                  value: tag,
                                  child: Text('#$tag'),
                                ),
                            ],
                            onChanged: (tag) => setState(() => _tag = tag),
                          ),
                          FilterChip(
                            label: const Text(AppStrings.favoritesOnly),
                            selected: _favoritesOnly,
                            onSelected: (value) =>
                                setState(() => _favoritesOnly = value),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      Text(
                        AppStrings.foundCount(results.length),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (results.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.search_off,
                    title: AppStrings.nothingFound,
                    message: AppStrings.nothingFoundHint,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.large,
                  ),
                  sliver: SliverList.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final material = results[index];
                      final discipline = snapshot.disciplineOf(material);
                      final topic = snapshot.topicOf(material);
                      return StudyMaterialTile(
                        material: material,
                        subtitle: discipline == null || topic == null
                            ? material.type.label
                            : AppStrings.materialPath(
                                discipline.title,
                                topic.title,
                              ),
                        dateText: DateFormatter.relative(material.updatedAt),
                        onTap: () => _open(material),
                        onFavoriteChanged: (value) =>
                            catalog.setFavorite(material.id, value: value),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
