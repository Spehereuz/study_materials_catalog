import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/theme/app_colors.dart';
import 'package:study_materials_catalog/data/models/catalog_snapshot.dart';
import 'package:study_materials_catalog/data/models/discipline.dart';
import 'package:study_materials_catalog/data/models/study_material.dart';
import 'package:study_materials_catalog/data/repositories/firestore_catalog_repository.dart';

const _userId = 'user-1';
final _date = DateTime(2026, 12, 11);

Discipline _discipline(String id, String title) => Discipline(
  id: id,
  title: title,
  teacher: 'Угриновський Б. В.',
  semester: 5,
  accent: AccentColor.indigo,
  icon: DisciplineIcon.code,
  createdAt: _date,
  updatedAt: _date,
);

Topic _topic(String id, String disciplineId, int order) => Topic(
  id: id,
  disciplineId: disciplineId,
  title: 'Тема $id',
  order: order,
  createdAt: _date,
  updatedAt: _date,
);

StudyMaterial _material(String id, String disciplineId, String topicId) =>
    StudyMaterial(
      id: id,
      disciplineId: disciplineId,
      topicId: topicId,
      type: StudyMaterialType.note,
      title: 'Матеріал $id',
      content: '# Конспект',
      createdAt: _date,
      updatedAt: _date,
    );

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreCatalogRepository repository;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreCatalogRepository(firestore: firestore);
    await repository.saveDiscipline(_userId, _discipline('d-1', 'Flutter'));
    await repository.saveDiscipline(_userId, _discipline('d-2', 'Бази даних'));
    await repository.saveTopic(_userId, _topic('t-1', 'd-1', 1));
    await repository.saveTopic(_userId, _topic('t-2', 'd-1', 2));
    await repository.saveTopic(_userId, _topic('t-3', 'd-2', 1));
    await repository.saveMaterial(_userId, _material('m-1', 'd-1', 't-1'));
    await repository.saveMaterial(_userId, _material('m-2', 'd-1', 't-2'));
    await repository.saveMaterial(_userId, _material('m-3', 'd-2', 't-3'));
  });

  test('documents are stored in the user subcollections', () async {
    final doc = await firestore.doc('users/$_userId/disciplines/d-1').get();
    expect(doc.data(), containsPair('title', 'Flutter'));
    expect(doc.data(), containsPair('color', 'indigo'));

    final materials = await firestore
        .collection('users/$_userId/materials')
        .get();
    expect(materials.docs, hasLength(3));
  });

  test('watch combines the three collections into one snapshot', () async {
    final snapshot = await repository.watch(_userId).first;
    expect(snapshot.disciplines.map((d) => d.title), ['Flutter', 'Бази даних']);
    expect(snapshot.topicsOf('d-1').map((t) => t.id), ['t-1', 't-2']);
    expect(snapshot.materialCount, 3);
  });

  test('other users do not see the catalog', () async {
    final snapshot = await repository.watch('user-2').first;
    expect(snapshot.isEmpty, isTrue);
  });

  test('watch emits again after a change', () async {
    final snapshots = repository.watch(_userId);
    expectLater(
      snapshots.map((s) => s.material('m-1')?.isFavorite),
      emitsThrough(isTrue),
    );
    await repository.setFavorite(_userId, 'm-1', value: true);
  });

  test('deleting a discipline removes its topics and materials', () async {
    await repository.deleteDiscipline(_userId, 'd-1');
    final snapshot = await repository.watch(_userId).first;
    expect(snapshot.disciplines.map((d) => d.id), ['d-2']);
    expect(snapshot.topics.map((t) => t.id), ['t-3']);
    expect(snapshot.materials.map((m) => m.id), ['m-3']);
  });

  test('deleting a topic removes its materials only', () async {
    await repository.deleteTopic(_userId, 't-1');
    final snapshot = await repository.watch(_userId).first;
    expect(snapshot.topicsOf('d-1').map((t) => t.id), ['t-2']);
    expect(snapshot.materials.map((m) => m.id), ['m-2', 'm-3']);
  });

  test('topic order, opening time and favorites are updated', () async {
    await repository.saveTopicOrder(_userId, [
      _topic('t-2', 'd-1', 1),
      _topic('t-1', 'd-1', 2),
    ]);
    final opened = DateTime(2026, 12, 11, 15);
    await repository.markOpened(_userId, 'm-2', opened);
    await repository.setFavorite(_userId, 'm-2', value: true);

    final snapshot = await repository.watch(_userId).first;
    expect(snapshot.topicsOf('d-1').map((t) => t.id), ['t-2', 't-1']);
    expect(snapshot.recent.single.lastOpenedAt, opened);
    expect(snapshot.favorites.single.id, 'm-2');
    expect(snapshot.syncStatus, isA<SyncStatus>());
  });

  test('a whole catalog is imported in one batch', () async {
    final snapshot = await repository.watch(_userId).first;
    await repository.importCatalog('user-2', snapshot);

    final imported = await repository.watch('user-2').first;
    expect(imported.disciplines, hasLength(2));
    expect(imported.topicCount, 3);
    expect(imported.materialCount, 3);
  });
}
