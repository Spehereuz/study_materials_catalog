import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/constants/app_strings.dart';
import 'package:study_materials_catalog/core/widgets/discipline_card.dart';
import 'package:study_materials_catalog/data/mock/mock_data.dart';
import 'package:study_materials_catalog/features/disciplines/materials_screen.dart';
import 'package:study_materials_catalog/features/materials/material_detail_screen.dart';
import 'package:study_materials_catalog/features/materials/material_form_screen.dart';

import '../helpers/fake_storage.dart';
import '../helpers/pump_app.dart';

/// Відкриває тему «Основи Flutter» дисципліни «Кросплатформне програмування».
Future<void> _openFlutterBasics(
  WidgetTester tester, {
  FakeFileStorage? storage,
  FakeFilePicker? filePicker,
  FakeLinkOpener? links,
}) async {
  await pumpApp(
    tester,
    user: MockData.demoUser,
    storage: storage,
    filePicker: filePicker,
    links: links,
  );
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

  testWidgets('files are uploaded, opened, saved and deleted', (tester) async {
    final storage = FakeFileStorage();
    final picker = FakeFilePicker();
    final links = FakeLinkOpener();
    await _openFlutterBasics(
      tester,
      storage: storage,
      filePicker: picker,
      links: links,
    );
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

    picker.next = [
      FakeFilePicker.file('Лекція 5.pdf', sizeBytes: 734003),
      FakeFilePicker.file('Відео.mp4'),
      FakeFilePicker.file('Великий архів.zip', sizeBytes: 30 * 1024 * 1024),
    ];
    await tester.tap(find.text(AppStrings.addFiles));
    await tester.pumpAndSettle();
    expect(picker.lastExtensions, contains('pdf'));
    expect(find.text('Лекція 5.pdf'), findsOneWidget);
    expect(
      find.textContaining(AppStrings.fileTypeNotSupported('Відео.mp4')),
      findsOneWidget,
    );
    expect(
      find.textContaining(AppStrings.fileTooLarge('Великий архів.zip', 25)),
      findsOneWidget,
    );
    final path = storage.files.keys.single;
    expect(path, startsWith('users/${MockData.demoUserId}/materials/m-'));
    expect(path, endsWith('.pdf'));
    expect(storage.files[path], 'application/pdf');

    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialDetailScreen), findsOneWidget);
    expect(find.text('Лекція 5.pdf'), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.openFile));
    await tester.tap(find.byTooltip(AppStrings.saveFile));
    await tester.pumpAndSettle();
    expect(links.opened.first.toString(), 'https://storage.test/$path');
    expect(links.opened.last.queryParameters['download'], 'Лекція 5.pdf');

    await tester.tap(find.byTooltip(AppStrings.delete));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, AppStrings.delete));
    await tester.pumpAndSettle();
    expect(storage.deleted, [path]);
    expect(storage.files, isEmpty);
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
