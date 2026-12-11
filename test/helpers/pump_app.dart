import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:study_materials_catalog/app.dart';
import 'package:study_materials_catalog/core/config/app_config.dart';
import 'package:study_materials_catalog/data/models/user_profile.dart';
import 'package:study_materials_catalog/data/repositories/catalog_repository.dart';
import 'package:study_materials_catalog/data/repositories/mock_auth_repository.dart';
import 'package:study_materials_catalog/data/repositories/settings_repository.dart';
import 'package:study_materials_catalog/features/settings/settings_controller.dart';

import 'fake_analytics.dart';
import 'fake_error_reporter.dart';
import 'fake_storage.dart';

/// Запускає застосунок із заглушками без затримок у вікні [size].
/// Якщо задано [user], сесія вже активна і відкривається головне вікно.
Future<MockAuthRepository> pumpApp(
  WidgetTester tester, {
  UserProfile? user,
  Size size = const Size(1280, 800),
  FakeAnalytics? analytics,
  FakeErrorReporter? errors,
  MockCatalogRepository? catalog,
  FakeFileStorage? storage,
  FakeFilePicker? filePicker,
  FakeLinkOpener? links,
  AppConfig config = AppConfig.dev,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final auth = MockAuthRepository(latency: Duration.zero, initialUser: user);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    StudyMaterialsApp(
      auth: auth,
      catalog: catalog ?? MockCatalogRepository(latency: Duration.zero),
      storage: storage ?? FakeFileStorage(),
      filePicker: filePicker ?? FakeFilePicker(),
      links: links ?? FakeLinkOpener(),
      analytics: analytics ?? FakeAnalytics(),
      errors: errors ?? FakeErrorReporter(),
      settings: SettingsController(SharedPreferencesSettingsRepository(prefs)),
      config: config,
    ),
  );
  await tester.pumpAndSettle();
  return auth;
}

/// Текстове поле за підписом.
Finder fieldWithLabel(String label) => find.widgetWithText(TextField, label);
