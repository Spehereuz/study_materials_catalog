import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/constants/app_strings.dart';
import 'package:study_materials_catalog/core/widgets/discipline_card.dart';
import 'package:study_materials_catalog/core/widgets/study_material_tile.dart';
import 'package:study_materials_catalog/data/mock/mock_data.dart';
import 'package:study_materials_catalog/data/repositories/catalog_repository.dart';
import 'package:study_materials_catalog/features/disciplines/materials_screen.dart';
import 'package:study_materials_catalog/features/disciplines/topics_screen.dart';

import '../helpers/fake_error_reporter.dart';
import '../helpers/pump_app.dart';

Future<void> _openDisciplines(WidgetTester tester) async {
  await tester.tap(find.text(AppStrings.navDisciplines).first);
  await tester.pumpAndSettle();
}

List<String> _cardTitles(WidgetTester tester) => tester
    .widgetList<DisciplineCard>(find.byType(DisciplineCard))
    .map((card) => card.discipline.title)
    .toList();

void main() {
  testWidgets('disciplines are sorted by semester', (tester) async {
    await pumpApp(tester, user: MockData.demoUser);
    await _openDisciplines(tester);
    expect(_cardTitles(tester).first, 'Аналіз вимог до ПЗ');

    await tester.tap(find.text(AppStrings.sortByTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.sortBySemester).last);
    await tester.pumpAndSettle();

    expect(_cardTitles(tester).first, 'Операційні системи');
  });

  testWidgets('new discipline is validated and created', (tester) async {
    await pumpApp(tester, user: MockData.demoUser);
    await _openDisciplines(tester);

    await tester.tap(find.text(AppStrings.newDiscipline));
    await tester.pumpAndSettle();
    await tester.enterText(
      fieldWithLabel(AppStrings.disciplineTitleLabel),
      'бази даних',
    );
    await tester.tap(find.text(AppStrings.save));
    await tester.pump();
    expect(find.text(AppStrings.disciplineExists), findsOneWidget);

    await tester.enterText(
      fieldWithLabel(AppStrings.disciplineTitleLabel),
      'Комп’ютерні мережі',
    );
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(_cardTitles(tester), contains('Комп’ютерні мережі'));
  });

  testWidgets('deleting a discipline asks and removes it', (tester) async {
    await pumpApp(tester, user: MockData.demoUser);
    await _openDisciplines(tester);

    await tester.tap(find.byTooltip(AppStrings.edit).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.delete));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.deleteDisciplineTitle), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, AppStrings.delete));
    await tester.pumpAndSettle();

    expect(find.byType(DisciplineCard), findsNWidgets(5));
  });

  testWidgets('failed delete keeps the discipline and shows an error', (
    tester,
  ) async {
    final catalog = MockCatalogRepository(latency: Duration.zero);
    final errors = FakeErrorReporter();
    await pumpApp(
      tester,
      user: MockData.demoUser,
      catalog: catalog,
      errors: errors,
    );
    await _openDisciplines(tester);
    expect(find.text(AppStrings.synced), findsOneWidget);

    catalog.failNextWrite = Exception('permission-denied');
    await tester.tap(find.byTooltip(AppStrings.edit).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.delete));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, AppStrings.delete));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.catalogDeleteFailed), findsOneWidget);
    expect(find.byType(DisciplineCard), findsNWidgets(6));
    expect(errors.errors.single.$2, 'Catalog: delete');
  });

  testWidgets('topics open, a topic is added, materials are filtered', (
    tester,
  ) async {
    await pumpApp(tester, user: MockData.demoUser);
    await _openDisciplines(tester);

    await tester.tap(
      find.widgetWithText(DisciplineCard, 'Кросплатформне програмування'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TopicsScreen), findsOneWidget);
    expect(find.text('Керування станом'), findsOneWidget);

    await tester.tap(find.text(AppStrings.newTopic));
    await tester.pumpAndSettle();
    await tester.enterText(fieldWithLabel(AppStrings.topicTitleLabel), 'Тести');
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(find.text('Тести'), findsOneWidget);

    await tester.tap(find.text('Основи Flutter'));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialsScreen), findsOneWidget);
    expect(find.byType(StudyMaterialTile), findsNWidgets(3));

    await tester.tap(find.text(AppStrings.filterLinks));
    await tester.pumpAndSettle();
    expect(find.byType(StudyMaterialTile), findsOneWidget);
    expect(find.text('Документація Flutter: Layout'), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();
    expect(find.byType(TopicsScreen), findsOneWidget);
  });
}
