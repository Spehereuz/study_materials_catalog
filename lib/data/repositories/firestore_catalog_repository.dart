import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/catalog_snapshot.dart';
import '../models/discipline.dart';
import '../models/study_material.dart';
import 'catalog_repository.dart';

/// Каталог користувача в Cloud Firestore (модель даних ЛР2):
///
/// * `users/{userId}/disciplines/{disciplineId}`;
/// * `users/{userId}/topics/{topicId}` — з полем `disciplineId`;
/// * `users/{userId}/materials/{materialId}` — з полями `topicId`
///   і `disciplineId`.
///
/// Firestore кешує документи на пристрої, тому каталог доступний офлайн,
/// а записи без мережі застосовуються локально й надсилаються на сервер
/// після відновлення зв'язку.
class FirestoreCatalogRepository implements CatalogRepository {
  FirestoreCatalogRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String userId) =>
      _db.collection('users').doc(userId);

  CollectionReference<Discipline> _disciplines(String userId) =>
      _user(userId)
          .collection('disciplines')
          .withConverter(
            fromFirestore: (doc, _) => Discipline.fromMap(doc.id, doc.data()!),
            toFirestore: (discipline, _) => discipline.toMap(),
          );

  CollectionReference<Topic> _topics(String userId) =>
      _user(userId)
          .collection('topics')
          .withConverter(
            fromFirestore: (doc, _) => Topic.fromMap(doc.id, doc.data()!),
            toFirestore: (topic, _) => topic.toMap(),
          );

  CollectionReference<StudyMaterial> _materials(String userId) =>
      _user(userId)
          .collection('materials')
          .withConverter(
            fromFirestore: (doc, _) =>
                StudyMaterial.fromMap(doc.id, doc.data()!),
            toFirestore: (material, _) => material.toMap(),
          );

  /// Поєднує три потоки колекцій в один знімок каталогу. Зміни метаданих
  /// теж надходять, щоб показувати стан синхронізації (FR-23).
  @override
  Stream<CatalogSnapshot> watch(String userId) {
    QuerySnapshot<Discipline>? disciplines;
    QuerySnapshot<Topic>? topics;
    QuerySnapshot<StudyMaterial>? materials;
    final subscriptions = <StreamSubscription<Object?>>[];
    late final StreamController<CatalogSnapshot> controller;

    void emit() {
      if (disciplines == null || topics == null || materials == null) return;
      final parts = [disciplines!, topics!, materials!];
      controller.add(
        CatalogSnapshot(
          disciplines: [for (final doc in disciplines!.docs) doc.data()],
          topics: [for (final doc in topics!.docs) doc.data()],
          materials: [for (final doc in materials!.docs) doc.data()],
          syncStatus: parts.any((p) => p.metadata.hasPendingWrites)
              ? SyncStatus.pending
              : parts.any((p) => p.metadata.isFromCache)
              ? SyncStatus.offline
              : SyncStatus.synced,
        ),
      );
    }

    StreamSubscription<QuerySnapshot<T>> listen<T>(
      Query<T> query,
      void Function(QuerySnapshot<T> snapshot) onData,
    ) {
      return query.snapshots(includeMetadataChanges: true).listen((snapshot) {
        onData(snapshot);
        emit();
      }, onError: controller.addError);
    }

    controller = StreamController<CatalogSnapshot>(
      onListen: () => subscriptions.addAll([
        listen(
          _disciplines(userId).orderBy('createdAt'),
          (s) => disciplines = s,
        ),
        listen(_topics(userId), (s) => topics = s),
        listen(_materials(userId).orderBy('createdAt'), (s) => materials = s),
      ]),
      onCancel: () => Future.wait([
        for (final subscription in subscriptions) subscription.cancel(),
      ]),
    );
    return controller.stream;
  }

  @override
  Future<void> saveDiscipline(String userId, Discipline discipline) =>
      _disciplines(userId).doc(discipline.id).set(discipline);

  /// Firestore не видаляє вкладені дані сам, тому теми й матеріали
  /// дисципліни видаляються в тій самій пакетній операції.
  @override
  Future<void> deleteDiscipline(String userId, String disciplineId) async {
    final topics = await _topics(userId)
        .where('disciplineId', isEqualTo: disciplineId)
        .get();
    final materials = await _materials(userId)
        .where('disciplineId', isEqualTo: disciplineId)
        .get();
    final batch = _db.batch();
    for (final doc in [...topics.docs, ...materials.docs]) {
      batch.delete(doc.reference);
    }
    batch.delete(_disciplines(userId).doc(disciplineId));
    await batch.commit();
  }

  @override
  Future<void> saveTopic(String userId, Topic topic) =>
      _topics(userId).doc(topic.id).set(topic);

  @override
  Future<void> saveTopicOrder(String userId, List<Topic> topics) {
    final batch = _db.batch();
    for (final topic in topics) {
      batch.update(_topics(userId).doc(topic.id), {'order': topic.order});
    }
    return batch.commit();
  }

  @override
  Future<void> deleteTopic(String userId, String topicId) async {
    final materials = await _materials(userId)
        .where('topicId', isEqualTo: topicId)
        .get();
    final batch = _db.batch();
    for (final doc in materials.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_topics(userId).doc(topicId));
    await batch.commit();
  }

  @override
  Future<void> saveMaterial(String userId, StudyMaterial material) =>
      _materials(userId).doc(material.id).set(material);

  @override
  Future<void> deleteMaterial(String userId, String materialId) =>
      _materials(userId).doc(materialId).delete();

  @override
  Future<void> setFavorite(
    String userId,
    String materialId, {
    required bool value,
  }) => _materials(userId).doc(materialId).update({'isFavorite': value});

  /// Пакетна операція Firestore вміщує до 500 записів, чого вистачає
  /// для демо-каталогу (50 документів).
  @override
  Future<void> importCatalog(String userId, CatalogSnapshot catalog) {
    final batch = _db.batch();
    for (final discipline in catalog.disciplines) {
      batch.set(_disciplines(userId).doc(discipline.id), discipline);
    }
    for (final topic in catalog.topics) {
      batch.set(_topics(userId).doc(topic.id), topic);
    }
    for (final material in catalog.materials) {
      batch.set(_materials(userId).doc(material.id), material);
    }
    return batch.commit();
  }

  @override
  Future<void> markOpened(String userId, String materialId, DateTime at) =>
      _materials(userId)
          .doc(materialId)
          .update({'lastOpenedAt': Timestamp.fromDate(at)});
}
