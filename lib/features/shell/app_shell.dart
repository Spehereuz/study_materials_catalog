import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/analytics_service.dart';
import '../../data/services/error_reporter.dart';
import '../auth/login_screen.dart';
import '../disciplines/disciplines_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import 'app_section.dart';
import 'catalog_controller.dart';
import 'section_navigator.dart';
import 'widgets/app_rail.dart';
import 'widgets/app_sidebar.dart';

/// Головне вікно після входу: навігація зліва і вміст обраного розділу.
/// Розділи перемикаються станом, а не маршрутами, тому навігація
/// не додає записів у стек [Navigator].
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialSection = AppSection.home});

  final AppSection initialSection;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late AppSection _section = widget.initialSection;
  AuthRepository? _auth;
  CatalogController? _catalog;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_auth != null) return;
    _auth = context.read<AuthRepository>()..addListener(_onAuthChanged);
    _catalog = context.read<CatalogController>()
      ..addListener(_onCatalogChanged);
    _logSection(_section);
  }

  @override
  void dispose() {
    _auth?.removeListener(_onAuthChanged);
    _catalog?.removeListener(_onCatalogChanged);
    super.dispose();
  }

  /// Записи в Firestore виконуються у фоні, тож про помилку
  /// завантаження чи збереження повідомляє оболонка.
  void _onCatalogChanged() {
    final catalog = _catalog;
    final error = catalog?.error;
    if (catalog == null || error == null || !mounted) return;
    showAppSnackBar(context, switch (error) {
      CatalogFailure.load => AppStrings.catalogLoadFailed,
      CatalogFailure.save => AppStrings.catalogSaveFailed,
      CatalogFailure.delete => AppStrings.catalogDeleteFailed,
    });
    catalog.clearError();
  }

  /// Сесія завершилася: вихід у профілі (FR-04) або обліковий запис
  /// видалено чи заблоковано в Firebase. Повертаємося до екрана входу.
  void _onAuthChanged() {
    if (_auth?.currentUser != null || !mounted) return;
    _auth?.removeListener(_onAuthChanged);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _select(AppSection section) {
    if (section == _section) return;
    setState(() => _section = section);
    _logSection(section);
  }

  /// Розділи перемикаються без маршрутів, тому перегляд реєструється тут.
  void _logSection(AppSection section) {
    unawaited(context.read<AnalyticsService>().logScreenView(section.name));
    unawaited(context.read<ErrorReporter>().log('screen: ${section.name}'));
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () =>
            _select(AppSection.search),
        const SingleActivator(LogicalKeyboardKey.comma, meta: true): () =>
            _select(AppSection.settings),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          // Оболонка перебудовується, коли змінюється користувач або каталог.
          body: Consumer2<AuthRepository, CatalogController>(
            builder: (context, auth, catalog, _) {
              final user = auth.currentUser;
              if (user == null) return const SizedBox.shrink();

              return LayoutBuilder(
                builder: (context, constraints) {
                  final isWide =
                      constraints.maxWidth >= AppBreakpoints.expanded;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isWide)
                        AppSidebar(
                          user: user,
                          disciplines: catalog.snapshot.disciplines,
                          selected: _section,
                          onSelect: _select,
                        )
                      else
                        AppRail(
                          user: user,
                          selected: _section,
                          onSelect: _select,
                        ),
                      Expanded(
                        child: ColoredBox(
                          color: Theme.of(context).colorScheme.surface,
                          child: KeyedSubtree(
                            key: ValueKey(_section),
                            child: _buildSection(user, catalog),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSection(UserProfile user, CatalogController catalog) {
    return switch (_section) {
      AppSection.home => SectionNavigator(
        child: HomeScreen(onOpenSection: _select),
      ),
      AppSection.disciplines => const SectionNavigator(
        child: DisciplinesScreen(),
      ),
      AppSection.search => const SectionNavigator(child: SearchScreen()),
      AppSection.profile => ProfileScreen(
        user: user,
        snapshot: catalog.snapshot,
      ),
      AppSection.settings => const SettingsScreen(),
    };
  }
}
