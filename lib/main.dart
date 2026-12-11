import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase/supabase.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/utils/app_log.dart';
import 'core/utils/window_title.dart';
import 'data/repositories/firebase_auth_repository.dart';
import 'data/repositories/file_storage_repository.dart';
import 'data/repositories/firestore_catalog_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/analytics_service.dart';
import 'data/services/error_reporter.dart';
import 'data/services/file_picker_service.dart';
import 'data/services/link_opener.dart';
import 'features/settings/settings_controller.dart';
import 'firebase_options.dart';
import 'supabase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Середовище задається під час збирання: --dart-define-from-file=config/dev.json
  // або config/prod.json.
  final config = AppConfig.fromEnvironment();
  AppLog.enabled = config.verboseLogging;
  await WindowTitle.set(config.appName);
  AppLog.d(
    'config',
    '${config.environment.name}: "${config.appName}", '
        'analytics ${config.analyticsEnabled ? 'on' : 'off'}',
  );
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Необроблені помилки Flutter і Dart надсилаються в Crashlytics як фатальні.
  final errors = CrashlyticsErrorReporter()..handleUncaughtErrors();
  await errors.setEnvironment(config.environment.name);

  // Перший екран залежить від збереженої сесії (FR-02), тому чекаємо,
  // доки Firebase Auth її прочитає.
  final auth = FirebaseAuthRepository(errors: errors);
  await auth.restoreSession();

  // Події аналітики та звіти про помилки прив'язуються до uid користувача.
  final analytics = FirebaseAnalyticsService();
  await analytics.setCollectionEnabled(config.analyticsEnabled);
  void syncUserId() {
    final userId = auth.currentUser?.id;
    AppLog.d('auth', userId == null ? 'signed out' : 'signed in as $userId');
    analytics.setUserId(userId);
    errors.setUserId(userId ?? '');
  }

  auth.addListener(syncUserId);
  syncUserId();

  // Тема й мова зберігаються на пристрої (FR-22).
  final settings = SettingsController(
    SharedPreferencesSettingsRepository(await SharedPreferences.getInstance()),
  );

  // Файли зберігаються в Supabase Storage: Firebase Storage для нових
  // проєктів потребує тарифу Blaze. Клієнт використовує лише Storage.
  final supabase = SupabaseClient(
    SupabaseOptions.url,
    SupabaseOptions.publishableKey,
  );

  runApp(
    StudyMaterialsApp(
      auth: auth,
      // Дисципліни, теми й матеріали зберігаються в Cloud Firestore.
      catalog: FirestoreCatalogRepository(),
      storage: SupabaseFileStorageRepository(
        supabase.storage,
        SupabaseOptions.bucket,
      ),
      filePicker: SystemFilePickerService(),
      links: UrlLauncherLinkOpener(),
      analytics: analytics,
      errors: errors,
      settings: settings,
      config: config,
    ),
  );
}
