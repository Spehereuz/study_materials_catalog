import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/disciplines_grid.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../data/models/study_material.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/analytics_service.dart';
import '../disciplines/widgets/discipline_form_dialog.dart';
import '../materials/material_detail_screen.dart';
import '../materials/material_form_screen.dart';
import '../shell/app_section.dart';
import '../shell/catalog_controller.dart';
import 'widgets/favorites_card.dart';
import 'widgets/recent_materials_card.dart';
import 'widgets/search_launcher.dart';

/// Головний екран (FR-08): привітання, пошук, швидкі дії,
/// нещодавні та обрані матеріали, картки дисциплін. Користувача і каталог
/// бере з Provider і перебудовується при їх зміні.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenSection});

  /// Від цієї ширини вмісту в заголовку показуються підписи кнопок.
  static const _wideHeaderWidth = 860.0;

  final ValueChanged<AppSection> onOpenSection;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthRepository>().currentUser;
    final catalog = context.watch<CatalogController>();
    final snapshot = catalog.snapshot;
    if (user == null) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideHeaderWidth;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: AppStrings.navHome,
              actions: _buildActions(context, isWide: isWide),
            ),
            Expanded(
              child: catalog.isLoading && snapshot.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : snapshot.isEmpty
                  ? _buildEmptyState(context)
                  : _buildContent(context, user, catalog),
            ),
          ],
        );
      },
    );
  }

  void _newDiscipline(BuildContext context) =>
      showDisciplineFormDialog(context);

  void _newMaterial(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const MaterialFormScreen()));
  }

  void _openMaterial(BuildContext context, StudyMaterial material) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MaterialDetailScreen(materialId: material.id),
      ),
    );
  }

  List<Widget> _buildActions(BuildContext context, {required bool isWide}) {
    if (!isWide) {
      return [
        IconButton(
          onPressed: () => onOpenSection(AppSection.search),
          tooltip: AppStrings.searchMaterialsHint,
          icon: const Icon(Icons.search),
        ),
        IconButton.outlined(
          onPressed: () => _newDiscipline(context),
          tooltip: AppStrings.newDiscipline,
          icon: const Icon(Icons.create_new_folder_outlined),
        ),
        IconButton.filled(
          onPressed: () => _newMaterial(context),
          tooltip: AppStrings.newMaterial,
          icon: const Icon(Icons.note_add_outlined),
        ),
      ];
    }
    return [
      SearchLauncher(onTap: () => onOpenSection(AppSection.search)),
      const SizedBox(width: AppSpacing.tiny),
      AppButton(
        label: AppStrings.newDiscipline,
        icon: Icons.add,
        variant: AppButtonVariant.secondary,
        onPressed: () => _newDiscipline(context),
      ),
      AppButton(
        label: AppStrings.newMaterial,
        icon: Icons.add,
        onPressed: () => _newMaterial(context),
      ),
    ];
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: EmptyState(
        icon: Icons.library_books_outlined,
        title: AppStrings.emptyCatalogTitle,
        message: AppStrings.emptyCatalogMessage,
        action: AppButton(
          label: AppStrings.createFirstDiscipline,
          icon: Icons.add,
          onPressed: () => _newDiscipline(context),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    UserProfile user,
    CatalogController catalog,
  ) {
    final snapshot = catalog.snapshot;
    final theme = Theme.of(context);
    void openMaterial(StudyMaterial material) =>
        _openMaterial(context, material);

    final recent = RecentMaterialsCard(
      snapshot: snapshot,
      onShowAll: () => onOpenSection(AppSection.search),
      onOpen: openMaterial,
      onFavoriteChanged: (material, value) {
        catalog.setFavorite(material.id, value: value);
        context.read<AnalyticsService>().logEvent(
          AnalyticsEvents.favoriteToggled,
          {
            AnalyticsEvents.paramMaterialId: material.id,
            AnalyticsEvents.paramFavorite: value ? 1 : 0,
          },
        );
      },
    );
    final favorites = FavoritesCard(snapshot: snapshot, onOpen: openMaterial);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppStrings.greeting(user.firstName),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.tiny),
              Text(
                AppStrings.catalogSummary(
                  snapshot.disciplines.length,
                  snapshot.topicCount,
                  snapshot.materialCount,
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < AppBreakpoints.twoColumnContent) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        recent,
                        const SizedBox(height: AppSpacing.large),
                        favorites,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: recent),
                      const SizedBox(width: AppSpacing.large),
                      Expanded(flex: 2, child: favorites),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xLarge),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.myDisciplines,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () => onOpenSection(AppSection.disciplines),
                    child: const Text(AppStrings.allDisciplines),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.small),
              DisciplinesGrid(
                disciplines: snapshot.disciplines,
                snapshot: snapshot,
                onOpen: (_) => onOpenSection(AppSection.disciplines),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
