import 'package:flutter/foundation.dart';

import '../../data/models/catalog_snapshot.dart';
import '../../data/models/discipline.dart';
import '../../data/models/study_material.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/catalog_repository.dart';

/// Стан каталогу: завантаження, створення, редагування й видалення
/// дисциплін, тем і матеріалів. Надається всьому застосунку через Provider
/// (ChangeNotifierProxyProvider), тому зміни одразу видно на всіх екранах.
///
/// До інтеграції з Cloud Firestore зміни зберігаються лише в пам'яті.
class CatalogController extends ChangeNotifier {
  CatalogController(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final CatalogRepository _repository;
  final DateTime Function() _clock;
  CatalogSnapshot _snapshot = CatalogSnapshot.empty;
  bool _isLoading = false;
  bool _isDisposed = false;
  int _nextId = 0;

  CatalogSnapshot get snapshot => _snapshot;
  bool get isLoading => _isLoading;

  /// Користувач, чий каталог завантажено.
  String? _userId;

  /// Викликається ProxyProvider при кожній зміні стану автентифікації:
  /// після входу завантажує каталог, після виходу очищає його.
  void syncUser(UserProfile? user) {
    if (user?.id == _userId) return;
    _userId = user?.id;
    if (user == null) {
      _snapshot = CatalogSnapshot.empty;
      _notify();
    } else {
      load(user);
    }
  }

  Future<void> load(UserProfile user) async {
    _isLoading = true;
    _notify();
    try {
      _snapshot = await _repository.fetch(user);
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// Новий ідентифікатор для об'єкта, створеного на пристрої.
  String newId(String prefix) =>
      '$prefix-${_clock().microsecondsSinceEpoch}-${_nextId++}';

  // ---------- Дисципліни (FR-09–FR-11) ----------

  /// Чи зайнята назва іншою дисципліною (FR-10).
  bool isDisciplineTitleTaken(String title, {String? exceptId}) {
    final normalized = title.trim().toLowerCase();
    return _snapshot.disciplines.any(
      (d) => d.id != exceptId && d.title.trim().toLowerCase() == normalized,
    );
  }

  /// Додає нову дисципліну або замінює наявну з тим самим id.
  void saveDiscipline(Discipline discipline) {
    _update(
      _snapshot.copyWith(
        disciplines: _upsert(_snapshot.disciplines, discipline, (d) => d.id),
      ),
    );
  }

  /// Видаляє дисципліну разом з її темами та матеріалами (FR-11).
  void deleteDiscipline(String disciplineId) {
    _update(
      _snapshot.copyWith(
        disciplines: [
          for (final d in _snapshot.disciplines)
            if (d.id != disciplineId) d,
        ],
        topics: [
          for (final t in _snapshot.topics)
            if (t.disciplineId != disciplineId) t,
        ],
        materials: [
          for (final m in _snapshot.materials)
            if (m.disciplineId != disciplineId) m,
        ],
      ),
    );
  }

  // ---------- Теми (FR-12–FR-14) ----------

  /// Додає тему в кінець дисципліни або змінює наявну (FR-13).
  void saveTopic(Topic topic) {
    final exists = _snapshot.topic(topic.id) != null;
    final saved = exists
        ? topic
        : topic.copyWith(order: _snapshot.topicCountOf(topic.disciplineId) + 1);
    _update(
      _snapshot.copyWith(topics: _upsert(_snapshot.topics, saved, (t) => t.id)),
    );
  }

  /// Змінює порядок тем після перетягування (FR-12). [newIndex] —
  /// позиція теми в списку, з якого її вже вилучено.
  void reorderTopics(String disciplineId, int oldIndex, int newIndex) {
    final ordered = _snapshot.topicsOf(disciplineId);
    ordered.insert(newIndex, ordered.removeAt(oldIndex));
    final orders = {for (final (i, t) in ordered.indexed) t.id: i + 1};
    _update(
      _snapshot.copyWith(
        topics: [
          for (final t in _snapshot.topics)
            orders.containsKey(t.id) ? t.copyWith(order: orders[t.id]) : t,
        ],
      ),
    );
  }

  /// Видаляє тему разом з її матеріалами (FR-14).
  void deleteTopic(String topicId) {
    _update(
      _snapshot.copyWith(
        topics: [
          for (final t in _snapshot.topics)
            if (t.id != topicId) t,
        ],
        materials: [
          for (final m in _snapshot.materials)
            if (m.topicId != topicId) m,
        ],
      ),
    );
  }

  // ---------- Матеріали (FR-15–FR-20) ----------

  void saveMaterial(StudyMaterial material) {
    _update(
      _snapshot.copyWith(
        materials: _upsert(_snapshot.materials, material, (m) => m.id),
      ),
    );
  }

  void deleteMaterial(String materialId) {
    _update(
      _snapshot.copyWith(
        materials: [
          for (final m in _snapshot.materials)
            if (m.id != materialId) m,
        ],
      ),
    );
  }

  /// Позначає матеріал відкритим, щоб він з'явився в «Нещодавніх» (FR-08).
  void markOpened(String materialId) {
    final material = _snapshot.material(materialId);
    if (material == null) return;
    saveMaterial(material.copyWith(lastOpenedAt: _clock()));
  }

  /// Позначка оновлюється в інтерфейсі одразу, без очікування сервера.
  Future<void> setFavorite(String materialId, {required bool value}) async {
    _update(_snapshot.withFavorite(materialId, value: value));
    await _repository.setFavorite(materialId, value: value);
  }

  void _update(CatalogSnapshot snapshot) {
    _snapshot = snapshot;
    _notify();
  }

  static List<T> _upsert<T>(List<T> items, T item, String Function(T) idOf) {
    final id = idOf(item);
    final exists = items.any((i) => idOf(i) == id);
    return exists
        ? [for (final i in items) idOf(i) == id ? item : i]
        : [...items, item];
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
