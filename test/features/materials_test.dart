import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/constants/app_strings.dart';
import 'package:study_materials_catalog/core/widgets/discipline_card.dart';
import 'package:study_materials_catalog/data/mock/mock_data.dart';
import 'package:study_materials_catalog/features/disciplines/materials_screen.dart';
import 'package:study_materials_catalog/features/materials/material_detail_screen.dart';
import 'package:study_materials_catalog/features/materials/material_form_screen.dart';

import '../helpers/pump_app.dart';

/// Відкриває тему «Основи Flutter» дисципліни «Кросплатформне програмування».
Future<void> _openFlutterBasics(WidgetTester tester) async {
  await pumpApp(tester, user: MockData.demoUser);
  await tester.tap(find.text(AppStrings.navDisciplines).first);
  await tester.pumpAndSettle();
  await tester.tap(
    find.widgetWithText(DisciplineCard, 'Кросплатформне програмування'),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Основи Flutter'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('note opens with formatted content', (tester) async {
    await _openFlutterBasics(tester);

    await tester.tap(find.text('Лекція 3. Віджети у Flutter'));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialDetailScreen), findsOneWidget);
    expect(find.text('Види віджетів'), findsOneWidget);
    expect(
      find.text('Кросплатформне програмування › Основи Flutter'),
      findsOneWidget,
    );
  });

  testWidgets('link material is validated, created and shown', (tester) async {
    await _openFlutterBasics(tester);
    await tester.tap(find.text(AppStrings.newMaterial));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialFormScreen), findsOneWidget);

    await tester.tap(find.text(AppStrings.materialTypeLink));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.titleRequired), findsOneWidget);
    expect(find.text(AppStrings.urlRequired), findsOneWidget);

    await tester.enterText(
      fieldWithLabel(AppStrings.materialTitleLabel),
      'Flutter cookbook',
    );
    await tester.enterText(fieldWithLabel(AppStrings.urlLabel), 'docs');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.urlInvalid), findsOneWidget);

    await tester.enterText(
      fieldWithLabel(AppStrings.urlLabel),
      'https://docs.flutter.dev/cookbook',
    );
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialDetailScreen), findsOneWidget);
    expect(find.text('https://docs.flutter.dev/cookbook'), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialsScreen), findsOneWidget);
    expect(find.text('Flutter cookbook'), findsOneWidget);
  });

  testWidgets('leaving a changed form asks to save', (tester) async {
    await _openFlutterBasics(tester);
    await tester.tap(find.text(AppStrings.newMaterial));
    await tester.pumpAndSettle();

    await tester.enterText(
      fieldWithLabel(AppStrings.materialTitleLabel),
      'Чернетка',
    );
    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.unsavedChangesTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.dontSave));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialsScreen), findsOneWidget);
    expect(find.text('Чернетка'), findsNothing);
  });

  testWidgets('file material needs at least one file', (tester) async {
    await _openFlutterBasics(tester);
    await tester.tap(find.text(AppStrings.newMaterial));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.materialTypeFile));
    await tester.pumpAndSettle();
    await tester.enterText(
      fieldWithLabel(AppStrings.materialTitleLabel),
      'Слайди',
    );
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.filesRequired), findsOneWidget);

    await tester.tap(find.text(AppStrings.addFiles));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(find.text('Конспект лекції.pdf'), findsOneWidget);
  });

  testWidgets('material is deleted after confirmation', (tester) async {
    await _openFlutterBasics(tester);
    await tester.tap(find.text('Row, Column і Stack'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AppStrings.delete));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, AppStrings.delete));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialsScreen), findsOneWidget);
    expect(find.text('Row, Column і Stack'), findsNothing);
  });
}
