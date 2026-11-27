import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/app.dart';
import 'package:study_materials_catalog/data/models/user_profile.dart';
import 'package:study_materials_catalog/data/repositories/catalog_repository.dart';
import 'package:study_materials_catalog/data/repositories/mock_auth_repository.dart';

import 'fake_analytics.dart';
import 'fake_error_reporter.dart';

/// Запускає застосунок із заглушками без затримок у вікні [size].
/// Якщо задано [user], сесія вже активна і відкривається головне вікно.
Future<MockAuthRepository> pumpApp(
  WidgetTester tester, {
  UserProfile? user,
  Size size = const Size(1280, 800),
  FakeAnalytics? analytics,
  FakeErrorReporter? errors,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final auth = MockAuthRepository(latency: Duration.zero, initialUser: user);
  await tester.pumpWidget(
    StudyMaterialsApp(
      auth: auth,
      catalog: MockCatalogRepository(latency: Duration.zero),
      analytics: analytics ?? FakeAnalytics(),
      errors: errors ?? FakeErrorReporter(),
    ),
  );
  await tester.pumpAndSettle();
  return auth;
}

/// Текстове поле за підписом.
Finder fieldWithLabel(String label) => find.widgetWithText(TextField, label);
