import 'package:flutter/material.dart';

import 'app_scope.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/services/analytics_service.dart';
import 'data/services/error_reporter.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/app_shell.dart';

/// Кореневий віджет: сервіси, тема і перший екран. Якщо сесія вже
/// активна, одразу відкривається головне вікно, інакше — екран входу (FR-02).
class StudyMaterialsApp extends StatelessWidget {
  const StudyMaterialsApp({
    super.key,
    required this.auth,
    required this.catalog,
    required this.analytics,
    required this.errors,
  });

  final AuthRepository auth;
  final CatalogRepository catalog;
  final AnalyticsService analytics;
  final ErrorReporter errors;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      auth: auth,
      catalog: catalog,
      analytics: analytics,
      errors: errors,
      child: MaterialApp(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: auth.currentUser == null ? const LoginScreen() : const AppShell(),
      ),
    );
  }
}
