import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/theme/app_colors.dart';
import 'package:study_materials_catalog/data/mock/mock_data.dart';
import 'package:study_materials_catalog/data/models/discipline.dart';
import 'package:study_materials_catalog/data/models/study_material.dart';
import 'package:study_materials_catalog/data/repositories/catalog_repository.dart';
import 'package:study_materials_catalog/features/shell/catalog_controller.dart';

Future<CatalogController> _loaded({MockCatalogRepository? repository}) async {
  final controller = CatalogController(
    repository ?? MockCatalogRepository(latency: Duration.zero),
  );
  controller.syncUser(MockData.demoUser);
  await pumpEventQueue();
  return controller;
}

void main() {
  test('catalog follows the signed-in user', () async {
    final controller = await _loaded();
    expect(controller.snapshot.disciplines, isNotEmpty);

    controller.syncUser(null);
    expect(controller.snapshot.isEmpty, isTrue);
  });

  test('discipline is created, renamed and deleted with its content', () async {
    final controller = await _loaded();
    final discipline = Discipline(
      id: controller.newId('d'),
      title: 'Комп’ютерні мережі',
      teacher: 'Петренко А. А.',
      semester: 6,
      accent: AccentColor.teal,
      icon: DisciplineIcon.terminal,
      createdAt: DateTime(2026, 11, 27),
      updatedAt: DateTime(2026, 11, 27),
    );

    await controller.saveDiscipline(discipline);
    expect(controller.isDisciplineTitleTaken(' комп’ютерні мережі'), isTrue);
    expect(
      controller.isDisciplineTitleTaken(
        'Комп’ютерні мережі',
        exceptId: discipline.id,
      ),
      isFalse,
    );

    final before = controller.snapshot.materialCount;
    final removed = controller.snapshot.materialCountOf('d-databases');
    await controller.deleteDiscipline('d-databases');
    expect(controller.snapshot.discipline('d-databases'), isNull);
    expect(controller.snapshot.topicsOf('d-databases'), isEmpty);
    expect(controller.snapshot.materialCount, before - removed);
  });

  test('new topic goes last and topics can be reordered', () async {
    final controller = await _loaded();
    await controller.saveTopic(
      Topic(
        id: controller.newId('t'),
        disciplineId: 'd-cross-platform',
        title: 'Навігація',
        order: 0,
        createdAt: DateTime(2026, 11, 27),
        updatedAt: DateTime(2026, 11, 27),
      ),
    );
    final titles = controller.snapshot
        .topicsOf('d-cross-platform')
        .map((t) => t.title);
    expect(titles.last, 'Навігація');

    await controller.reorderTopics('d-cross-platform', 4, 0);
    expect(
      controller.snapshot.topicsOf('d-cross-platform').first.title,
      'Навігація',
    );
  });

  test('material is saved, opened and deleted', () async {
    final controller = await _loaded();
    final material = StudyMaterial(
      id: controller.newId('m'),
      disciplineId: 'd-os',
      topicId: 't-memory',
      type: StudyMaterialType.link,
      title: 'Віртуальна пам’ять',
      url: 'https://example.com/vm',
      createdAt: DateTime(2026, 11, 27),
      updatedAt: DateTime(2026, 11, 27),
    );

    await controller.saveMaterial(material);
    expect(controller.snapshot.materialsOfTopic('t-memory'), hasLength(2));

    await controller.markOpened(material.id);
    expect(controller.snapshot.recent.first.id, material.id);

    await controller.deleteMaterial(material.id);
    expect(controller.snapshot.material(material.id), isNull);
  });

  test('failed write is reported and keeps the catalog unchanged', () async {
    final repository = MockCatalogRepository(latency: Duration.zero);
    final controller = await _loaded(repository: repository);
    final before = controller.snapshot.disciplines.length;

    repository.failNextWrite = Exception('permission-denied');
    await controller.deleteDiscipline('d-databases');
    expect(controller.error, CatalogFailure.delete);
    expect(controller.snapshot.disciplines, hasLength(before));

    controller.clearError();
    expect(controller.error, isNull);
  });
}
