import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/discipline_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../data/models/catalog_snapshot.dart';
import '../../data/models/discipline.dart';
import '../shell/catalog_controller.dart';
import 'topics_screen.dart';
import 'widgets/discipline_form_dialog.dart';

/// Сортування списку дисциплін (FR-09).
enum DisciplineSort {
  title(AppStrings.sortByTitle),
  semester(AppStrings.sortBySemester),
  updated(AppStrings.sortByUpdated);

  const DisciplineSort(this.label);

  final String label;

  List<Discipline> apply(List<Discipline> disciplines) {
    final sorted = [...disciplines];
    switch (this) {
      case DisciplineSort.title:
        sorted.sort((a, b) => a.title.compareTo(b.title));
      case DisciplineSort.semester:
        sorted.sort((a, b) {
          final bySemester = a.semester.compareTo(b.semester);
          return bySemester != 0 ? bySemester : a.title.compareTo(b.title);
        });
      case DisciplineSort.updated:
        sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    return sorted;
  }
}

enum _DisciplineAction { edit, delete }

/// Екран дисциплін S5 (FR-09–FR-11): сітка карток із сортуванням,
/// створення, редагування й видалення.
class DisciplinesScreen extends StatefulWidget {
  const DisciplinesScreen({super.key});

  @override
  State<DisciplinesScreen> createState() => _DisciplinesScreenState();
}

class _DisciplinesScreenState extends State<DisciplinesScreen> {
  /// Обране сортування — ефемерний стан, що належить лише цьому екрану.
  var _sort = DisciplineSort.title;

  Future<void> _create() async {
    final created = await showDisciplineFormDialog(context);
    if (created != null && mounted) {
      showAppSnackBar(context, AppStrings.saved);
    }
  }

  Future<void> _onAction(
    Discipline discipline,
    _DisciplineAction action,
  ) async {
    switch (action) {
      case _DisciplineAction.edit:
        await showDisciplineFormDialog(context, discipline: discipline);
      case _DisciplineAction.delete:
        await _delete(discipline);
    }
  }

  Future<void> _delete(Discipline discipline) async {
    final catalog = context.read<CatalogController>();
    final snapshot = catalog.snapshot;
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.delete_outline,
      title: AppStrings.deleteDisciplineTitle,
      message: AppStrings.deleteDisciplineMessage(
        discipline.title,
        snapshot.topicCountOf(discipline.id),
        snapshot.materialCountOf(discipline.id),
      ),
      confirmLabel: AppStrings.delete,
    );
    if (!confirmed || !mounted) return;
    catalog.deleteDiscipline(discipline.id);
    showAppSnackBar(context, AppStrings.deleted);
  }

  void _open(Discipline discipline) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TopicsScreen(disciplineId: discipline.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Екран перебудовується при кожній зміні каталогу.
    final snapshot = context.watch<CatalogController>().snapshot;
    final disciplines = _sort.apply(snapshot.disciplines);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, meta: true): _create,
      },
      child: Focus(
        autofocus: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: AppStrings.navDisciplines,
              actions: [
                PopupMenuButton<DisciplineSort>(
                  tooltip: AppStrings.sortBy,
                  initialValue: _sort,
                  onSelected: (sort) => setState(() => _sort = sort),
                  itemBuilder: (_) => [
                    for (final sort in DisciplineSort.values)
                      PopupMenuItem(value: sort, child: Text(sort.label)),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.small,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.sort, size: 20),
                        const SizedBox(width: AppSpacing.tiny),
                        Text(_sort.label),
                      ],
                    ),
                  ),
                ),
                AppButton(
                  label: AppStrings.newDiscipline,
                  icon: Icons.add,
                  onPressed: _create,
                ),
              ],
            ),
            Expanded(
              child: disciplines.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.large),
                      child: EmptyState(
                        icon: Icons.school_outlined,
                        title: AppStrings.emptyCatalogTitle,
                        message: AppStrings.noDisciplinesMessage,
                        action: AppButton(
                          label: AppStrings.createFirstDiscipline,
                          icon: Icons.add,
                          onPressed: _create,
                        ),
                      ),
                    )
                  : _DisciplinesGridView(
                      disciplines: disciplines,
                      snapshot: snapshot,
                      onOpen: _open,
                      onAction: _onAction,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Сітка дисциплін на GridView.builder: картки будуються лише тоді,
/// коли потрапляють в область прокручування.
class _DisciplinesGridView extends StatelessWidget {
  const _DisciplinesGridView({
    required this.disciplines,
    required this.snapshot,
    required this.onOpen,
    required this.onAction,
  });

  static const _maxCardWidth = 280.0;
  static const _cardHeight = 188.0;

  final List<Discipline> disciplines;
  final CatalogSnapshot snapshot;
  final ValueChanged<Discipline> onOpen;
  final void Function(Discipline, _DisciplineAction) onAction;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.large),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: _maxCardWidth,
        mainAxisExtent: _cardHeight,
        crossAxisSpacing: AppSpacing.medium,
        mainAxisSpacing: AppSpacing.medium,
      ),
      itemCount: disciplines.length,
      itemBuilder: (context, index) {
        final discipline = disciplines[index];
        return DisciplineCard(
          discipline: discipline,
          topicCount: snapshot.topicCountOf(discipline.id),
          materialCount: snapshot.materialCountOf(discipline.id),
          subtitle:
              '${discipline.teacher} · ${AppStrings.semester(discipline.semester)}',
          onTap: () => onOpen(discipline),
          menu: PopupMenuButton<_DisciplineAction>(
            tooltip: AppStrings.edit,
            onSelected: (action) => onAction(discipline, action),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _DisciplineAction.edit,
                child: Text(AppStrings.edit),
              ),
              PopupMenuItem(
                value: _DisciplineAction.delete,
                child: Text(AppStrings.delete),
              ),
            ],
          ),
        );
      },
    );
  }
}
