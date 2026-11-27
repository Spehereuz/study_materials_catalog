import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/repositories/firebase_auth_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/analytics_service.dart';
import 'data/services/error_reporter.dart';
import 'features/settings/settings_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Необроблені помилки Flutter і Dart надсилаються в Crashlytics як фатальні.
  final errors = CrashlyticsErrorReporter()..handleUncaughtErrors();

  // Перший екран залежить від збереженої сесії (FR-02), тому чекаємо,
  // доки Firebase Auth її прочитає.
  final auth = FirebaseAuthRepository(errors: errors);
  await auth.restoreSession();

  // Події аналітики та звіти про помилки прив'язуються до uid користувача.
  final analytics = FirebaseAnalyticsService();
  void syncUserId() {
    final userId = auth.currentUser?.id;
    analytics.setUserId(userId);
    errors.setUserId(userId ?? '');
  }

  auth.addListener(syncUserId);
  syncUserId();

  // Тема й мова зберігаються на пристрої (FR-22).
  final settings = SettingsController(
    SharedPreferencesSettingsRepository(await SharedPreferences.getInstance()),
  );

  runApp(
    StudyMaterialsApp(
      auth: auth,
      // Дані каталогу — заглушка до інтеграції з Cloud Firestore.
      catalog: MockCatalogRepository(demoForAllUsers: true),
      analytics: analytics,
      errors: errors,
      settings: settings,
    ),
  );
}
