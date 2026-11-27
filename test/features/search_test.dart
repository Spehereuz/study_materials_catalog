import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/constants/app_strings.dart';
import 'package:study_materials_catalog/core/widgets/study_material_tile.dart';
import 'package:study_materials_catalog/data/mock/mock_data.dart';
import 'package:study_materials_catalog/features/materials/material_detail_screen.dart';

import '../helpers/pump_app.dart';

Future<void> _openSearch(WidgetTester tester) async {
  await pumpApp(tester, user: MockData.demoUser);
  await tester.tap(find.text(AppStrings.navSearch));
  await tester.pumpAndSettle();
}

Finder get _queryField =>
    find.widgetWithText(TextField, AppStrings.searchFieldHint);

void main() {
  testWidgets('query matches titles, tags and note text', (tester) async {
    await _openSearch(tester);
    expect(find.text(AppStrings.foundCount(28)), findsOneWidget);

    await tester.enterText(_queryField, 'sql');
    await tester.pump();
    expect(find.text(AppStrings.foundCount(2)), findsOneWidget);

    await tester.enterText(_queryField, 'StatefulWidget');
    await tester.pump();
    expect(find.text('Лекція 3. Віджети у Flutter'), findsOneWidget);
    expect(find.byType(StudyMaterialTile), findsOneWidget);
  });

  testWidgets('filters narrow the results and show the empty state', (
    tester,
  ) async {
    await _openSearch(tester);

    await tester.tap(find.text(AppStrings.favoritesOnly));
    await tester.pump();
    expect(find.text(AppStrings.foundCount(3)), findsOneWidget);

    await tester.tap(find.text(AppStrings.filterFiles));
    await tester.pump();
    expect(find.text(AppStrings.nothingFound), findsOneWidget);
  });

  testWidgets('result opens the material page', (tester) async {
    await _openSearch(tester);
    await tester.enterText(_queryField, 'ACID');
    await tester.pump();

    await tester.tap(find.text('Властивості ACID'));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialDetailScreen), findsOneWidget);
  });
}
