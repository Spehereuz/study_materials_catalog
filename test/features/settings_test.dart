import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:study_materials_catalog/core/constants/app_strings.dart';
import 'package:study_materials_catalog/data/mock/mock_data.dart';
import 'package:study_materials_catalog/data/repositories/settings_repository.dart';
import 'package:study_materials_catalog/features/settings/settings_screen.dart';

import '../helpers/fake_error_reporter.dart';
import '../helpers/pump_app.dart';

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip(AppStrings.navSettings));
  await tester.pumpAndSettle();
  expect(find.text(AppStrings.diagnostics), findsOneWidget);
}

void main() {
  testWidgets('test error is recorded as non-fatal', (tester) async {
    final errors = FakeErrorReporter();
    await pumpApp(tester, user: MockData.demoUser, errors: errors);
    await _openSettings(tester);

    await tester.tap(find.text(AppStrings.sendTestError));
    await tester.pumpAndSettle();

    final (error, reason, fatal) = errors.errors.single;
    expect(error, isA<DiagnosticsTestException>());
    expect(reason, AppStrings.testCrashReason);
    expect(fatal, isFalse);
    expect(find.text(AppStrings.testErrorSent), findsOneWidget);
  });

  testWidgets('test crash throws an uncaught exception', (tester) async {
    await pumpApp(tester, user: MockData.demoUser);
    await _openSettings(tester);

    await tester.tap(find.text(AppStrings.causeTestCrash));
    await tester.pump();

    expect(tester.takeException(), isA<DiagnosticsTestException>());
  });

  testWidgets('screen changes are kept as report breadcrumbs', (tester) async {
    final errors = FakeErrorReporter();
    await pumpApp(tester, user: MockData.demoUser, errors: errors);
    await _openSettings(tester);

    expect(errors.logs, ['screen: home', 'screen: settings']);
  });

  testWidgets('dark theme is applied and saved', (tester) async {
    await pumpApp(tester, user: MockData.demoUser);
    await _openSettings(tester);

    await tester.tap(find.text(AppStrings.themeDark));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString(SharedPreferencesSettingsRepository.themeModeKey),
      'dark',
    );
  });
}
