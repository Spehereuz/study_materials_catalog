import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/config/app_config.dart';
import 'package:study_materials_catalog/core/constants/app_strings.dart';
import 'package:study_materials_catalog/core/widgets/environment_badge.dart';
import 'package:study_materials_catalog/data/mock/mock_data.dart';

import '../helpers/pump_app.dart';

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip(AppStrings.navSettings));
  await tester.pumpAndSettle();
}

String? _windowTitle(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp)).title;

void main() {
  testWidgets('dev build shows the badge, title and diagnostics', (
    tester,
  ) async {
    await pumpApp(tester, user: MockData.demoUser);

    expect(_windowTitle(tester), 'Каталог матеріалів DEV');
    expect(find.byType(EnvironmentBadge), findsOneWidget);

    await _openSettings(tester);
    expect(find.text(AppStrings.diagnostics), findsOneWidget);
  });

  testWidgets('prod build has no badge and no diagnostics', (tester) async {
    await pumpApp(tester, user: MockData.demoUser, config: AppConfig.prod);

    expect(_windowTitle(tester), 'Каталог навчальних матеріалів');
    expect(find.byType(EnvironmentBadge), findsNothing);

    await _openSettings(tester);
    expect(find.text(AppStrings.appearance), findsOneWidget);
    expect(find.text(AppStrings.diagnostics), findsNothing);
  });

  testWidgets('compact window shows the badge in the rail', (tester) async {
    await pumpApp(tester, user: MockData.demoUser, size: const Size(700, 600));
    expect(find.byType(EnvironmentBadge), findsOneWidget);
  });
}
