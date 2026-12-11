import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/services/analytics_service.dart';
import 'data/services/error_reporter.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_controller.dart';
import 'features/shell/app_shell.dart';
import 'features/shell/catalog_controller.dart';

/// Кореневий віджет: надає сервіси і стан застосунку через Provider,
/// задає тему і перший екран. Якщо сесія вже активна, одразу відкривається
/// головне вікно, інакше — екран входу (FR-02).
class StudyMaterialsApp extends StatelessWidget {
  const StudyMaterialsApp({
    super.key,
    required this.auth,
    required this.catalog,
    required this.analytics,
    required this.errors,
    required this.settings,
  });

  final AuthRepository auth;
  final CatalogRepository catalog;
  final AnalyticsService analytics;
  final ErrorReporter errors;
  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Стан автентифікації: вхід, реєстрація, профіль користувача.
        ChangeNotifierProvider<AuthRepository>.value(value: auth),
        Provider<CatalogRepository>.value(value: catalog),
        Provider<AnalyticsService>.value(value: analytics),
        Provider<ErrorReporter>.value(value: errors),
        // Тема й мова, збережені в SharedPreferences (FR-22).
        ChangeNotifierProvider<SettingsController>.value(value: settings),
        // Каталог користувача завантажується після входу і очищається
        // після виходу, тому залежить від стану автентифікації.
        ChangeNotifierProxyProvider<AuthRepository, CatalogController>(
          create: (context) => CatalogController(
            context.read<CatalogRepository>(),
            errors: context.read<ErrorReporter>(),
          ),
          update: (_, auth, controller) =>
              controller!..syncUser(auth.currentUser),
        ),
      ],
      // Застосунок перебудовується, коли користувач змінює тему.
      child: Consumer<SettingsController>(
        builder: (context, settings, _) => MaterialApp(
          title: AppStrings.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          home: auth.currentUser == null
              ? const LoginScreen()
              : const AppShell(),
        ),
      ),
    );
  }
}
