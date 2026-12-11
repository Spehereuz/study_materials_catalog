import 'dart:async';

import '../mock/mock_data.dart';
import '../models/catalog_snapshot.dart';
import '../models/discipline.dart';
import '../models/study_material.dart';

/// Джерело даних каталогу: дисципліни, теми й матеріали користувача
/// [userId]. Читання — через потік [watch], який видає новий знімок
/// після кожної зміни; записи змінюють окремі документи.
abstract interface class CatalogRepository {
  /// Каталог користувача. Перший знімок надходить після завантаження,
  /// наступні — після кожної зміни, зокрема зробленої на цьому пристрої.
  Stream<CatalogSnapshot> watch(String userId);

  /// Створює дисципліну або перезаписує наявну з тим самим id (FR-10).
  Future<void> saveDiscipline(String userId, Discipline discipline);

  /// Видаляє дисципліну разом з її темами та матеріалами (FR-11).
  Future<void> deleteDiscipline(String userId, String disciplineId);

  /// Створює тему або перезаписує наявну (FR-13).
  Future<void> saveTopic(String userId, Topic topic);

  /// Записує новий порядок тем однією операцією (FR-12).
  Future<void> saveTopicOrder(String userId, List<Topic> topics);

  /// Видаляє тему разом з її матеріалами (FR-14).
  Future<void> deleteTopic(String userId, String topicId);

  /// Створює матеріал або перезаписує наявний (FR-17).
  Future<void> saveMaterial(String userId, StudyMaterial material);

  Future<void> deleteMaterial(String userId, String materialId);

  /// Додає матеріал до обраного або прибирає з нього (FR-20).
  Future<void> setFavorite(
    String userId,
    String materialId, {
    required bool value,
  });

  /// Запам'ятовує, коли матеріал відкривали востаннє (FR-08).
  Future<void> markOpened(String userId, String materialId, DateTime at);

  /// Записує весь [catalog] однією операцією, перезаписуючи документи
  /// з тими самими id (демо-каталог у розділі «Діагностика»).
  Future<void> importCatalog(String userId, CatalogSnapshot catalog);
}

/// Каталог у пам'яті для тестів і роботи без Firebase. Демо-користувач
/// отримує каталог з макетів ЛР2, інші — порожній. Як і Firestore,
/// заглушка одразу показує зміну в [watch], а [latency] імітує
/// очікування відповіді сервера.
class MockCatalogRepository implements CatalogRepository {
  MockCatalogRepository({
    this.latency = const Duration(milliseconds: 400),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration latency;
  final DateTime Function() _clock;
  final _catalogs = <String, CatalogSnapshot>{};
  // Синхронні потоки: зміна видна в [watch] одразу після запису.
  final _changes = StreamController<String>.broadcast(sync: true);

  /// Помилка, з якою завершиться наступний запис (для тестів).
  Object? failNextWrite;

  CatalogSnapshot _catalogOf(String userId) =>
      _catalogs[userId] ??= userId == MockData.demoUserId
      ? MockData.catalog(_clock())
      : CatalogSnapshot.empty;

  @override
  Stream<CatalogSnapshot> watch(String userId) {
    late final StreamController<CatalogSnapshot> controller;
    StreamSubscription<String>? changes;
    controller = StreamController<CatalogSnapshot>(
      sync: true,
      onListen: () async {
        changes = _changes.stream
            .where((id) => id == userId)
            .listen((_) => controller.add(_catalogOf(userId)));
        await _simulateNetwork();
        if (!controller.isClosed) controller.add(_catalogOf(userId));
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<void> saveDiscipline(String userId, Discipline discipline) => _write(
    userId,
    (c) => c.copyWith(
      disciplines: _upsert(c.disciplines, discipline, (d) => d.id),
    ),
  );

  @override
  Future<void> deleteDiscipline(String userId, String disciplineId) => _write(
    userId,
    (c) => c.copyWith(
      disciplines: [
        for (final d in c.disciplines)
          if (d.id != disciplineId) d,
      ],
      topics: [
        for (final t in c.topics)
          if (t.disciplineId != disciplineId) t,
      ],
      materials: [
        for (final m in c.materials)
          if (m.disciplineId != disciplineId) m,
      ],
    ),
  );

  @override
  Future<void> saveTopic(String userId, Topic topic) => _write(
    userId,
    (c) => c.copyWith(topics: _upsert(c.topics, topic, (t) => t.id)),
  );

  @override
  Future<void> saveTopicOrder(String userId, List<Topic> topics) {
    final orders = {for (final t in topics) t.id: t.order};
    return _write(
      userId,
      (c) => c.copyWith(
        topics: [
          for (final t in c.topics)
            orders.containsKey(t.id) ? t.copyWith(order: orders[t.id]) : t,
        ],
      ),
    );
  }

  @override
  Future<void> deleteTopic(String userId, String topicId) => _write(
    userId,
    (c) => c.copyWith(
      topics: [
        for (final t in c.topics)
          if (t.id != topicId) t,
      ],
      materials: [
        for (final m in c.materials)
          if (m.topicId != topicId) m,
      ],
    ),
  );

  @override
  Future<void> saveMaterial(String userId, StudyMaterial material) => _write(
    userId,
    (c) => c.copyWith(materials: _upsert(c.materials, material, (m) => m.id)),
  );

  @override
  Future<void> deleteMaterial(String userId, String materialId) => _write(
    userId,
    (c) => c.copyWith(
      materials: [
        for (final m in c.materials)
          if (m.id != materialId) m,
      ],
    ),
  );

  @override
  Future<void> setFavorite(
    String userId,
    String materialId, {
    required bool value,
  }) => _write(userId, (c) => c.withFavorite(materialId, value: value));

  @override
  Future<void> markOpened(String userId, String materialId, DateTime at) =>
      _write(
        userId,
        (c) => c.copyWith(
          materials: [
            for (final m in c.materials)
              m.id == materialId ? m.copyWith(lastOpenedAt: at) : m,
          ],
        ),
      );

  @override
  Future<void> importCatalog(String userId, CatalogSnapshot catalog) => _write(
    userId,
    (c) => c.copyWith(
      disciplines: catalog.disciplines.fold<List<Discipline>>(
        c.disciplines,
        (all, d) => _upsert(all, d, (d) => d.id),
      ),
      topics: catalog.topics.fold<List<Topic>>(
        c.topics,
        (all, t) => _upsert(all, t, (t) => t.id),
      ),
      materials: catalog.materials.fold<List<StudyMaterial>>(
        c.materials,
        (all, m) => _upsert(all, m, (m) => m.id),
      ),
    ),
  );

  Future<void> _write(
    String userId,
    CatalogSnapshot Function(CatalogSnapshot catalog) change,
  ) async {
    final error = failNextWrite;
    if (error != null) {
      failNextWrite = null;
      await _simulateNetwork();
      throw error;
    }
    _catalogs[userId] = change(_catalogOf(userId));
    _changes.add(userId);
    await _simulateNetwork();
  }

  static List<T> _upsert<T>(List<T> items, T item, String Function(T) idOf) {
    final id = idOf(item);
    final exists = items.any((i) => idOf(i) == id);
    return exists
        ? [for (final i in items) idOf(i) == id ? item : i]
        : [...items, item];
  }

  Future<void> _simulateNetwork() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);
}
