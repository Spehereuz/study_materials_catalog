import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/utils/app_log.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/catalog_snapshot.dart';
import '../../data/models/discipline.dart';
import '../../data/models/study_material.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/file_storage_repository.dart';
import '../../data/services/error_reporter.dart';

/// Стан каталогу: завантаження, створення, редагування й видалення
/// дисциплін, тем і матеріалів. Надається всьому застосунку через Provider
/// (ChangeNotifierProxyProvider), тому зміни одразу видно на всіх екранах.
///
/// Каталог читається з потоку [CatalogRepository.watch], а зміни
/// записуються в репозиторій (Cloud Firestore). Новий знімок приходить
/// з потоку одразу після запису, ще до відповіді сервера, тож екрани
/// не чекають мережі. Якщо запис не вдався, [error] містить повідомлення.
/// Під час видалення матеріалів їхні файли видаляються і зі сховища.
class CatalogController extends ChangeNotifier {
  CatalogController(
    this._repository, {
    this._storage,
    this._errors,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final CatalogRepository _repository;
  final FileStorageRepository? _storage;
  final ErrorReporter? _errors;
  final DateTime Function() _clock;
  StreamSubscription<CatalogSnapshot>? _subscription;
  CatalogSnapshot _snapshot = CatalogSnapshot.empty;
  bool _isLoading = false;
  bool _isDisposed = false;
  int _nextId = 0;
  CatalogFailure? _error;

  CatalogSnapshot get snapshot => _snapshot;
  bool get isLoading => _isLoading;

  /// Остання помилка завантаження чи запису; [clearError] скидає її,
  /// коли екран показав повідомлення.
  CatalogFailure? get error => _error;

  /// Користувач, чий каталог завантажено.
  String? _userId;

  /// Викликається ProxyProvider при кожній зміні стану автентифікації:
  /// після входу підписується на каталог, після виходу очищає його.
  void syncUser(UserProfile? user) {
    if (user?.id == _userId) return;
    _userId = user?.id;
    _subscription?.cancel();
    _subscription = null;
    _snapshot = CatalogSnapshot.empty;
    _error = null;
    _isLoading = user != null;
    _notify();
    if (user == null) return;

    _subscription = _repository
        .watch(user.id)
        .listen(
          (snapshot) {
            AppLog.d(
              'catalog',
              'snapshot: ${snapshot.disciplines.length} disciplines, '
                  '${snapshot.topicCount} topics, '
                  '${snapshot.materialCount} materials, '
                  '${snapshot.syncStatus.name}',
            );
            _snapshot = snapshot;
            _isLoading = false;
            _notify();
          },
          onError: (Object error, StackTrace stack) {
            _isLoading = false;
            _fail(CatalogFailure.load, error, stack);
          },
        );
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    _notify();
  }

  /// Новий ідентифікатор документа, створеного на пристрої.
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

  /// Створює нову дисципліну або змінює наявну з тим самим id.
  Future<void> saveDiscipline(Discipline discipline) => _write(
    'saveDiscipline ${discipline.id}',
    (userId) => _repository.saveDiscipline(userId, discipline),
  );

  /// Видаляє дисципліну разом з її темами та матеріалами (FR-11).
  Future<void> deleteDiscipline(String disciplineId) => _write(
    'deleteDiscipline $disciplineId',
    (userId) => _repository.deleteDiscipline(userId, disciplineId),
    failure: CatalogFailure.delete,
    files: _filesOf(
      _snapshot.materials.where((m) => m.disciplineId == disciplineId),
    ),
  );

  // ---------- Теми (FR-12–FR-14) ----------

  /// Додає тему в кінець дисципліни або змінює наявну (FR-13).
  Future<void> saveTopic(Topic topic) {
    final exists = _snapshot.topic(topic.id) != null;
    final saved = exists
        ? topic
        : topic.copyWith(order: _snapshot.topicCountOf(topic.disciplineId) + 1);
    return _write(
      'saveTopic ${saved.id}',
      (userId) => _repository.saveTopic(userId, saved),
    );
  }

  /// Змінює порядок тем після перетягування (FR-12). [newIndex] —
  /// позиція теми в списку, з якого її вже вилучено. Записуються лише
  /// теми, чий номер змінився.
  Future<void> reorderTopics(String disciplineId, int oldIndex, int newIndex) {
    final ordered = _snapshot.topicsOf(disciplineId);
    ordered.insert(newIndex, ordered.removeAt(oldIndex));
    final changed = [
      for (final (i, topic) in ordered.indexed)
        if (topic.order != i + 1) topic.copyWith(order: i + 1),
    ];
    if (changed.isEmpty) return Future.value();
    return _write(
      'saveTopicOrder ${changed.length} topics',
      (userId) => _repository.saveTopicOrder(userId, changed),
    );
  }

  /// Видаляє тему разом з її матеріалами (FR-14).
  Future<void> deleteTopic(String topicId) => _write(
    'deleteTopic $topicId',
    (userId) => _repository.deleteTopic(userId, topicId),
    failure: CatalogFailure.delete,
    files: _filesOf(_snapshot.materialsOfTopic(topicId)),
  );

  // ---------- Матеріали (FR-15–FR-20) ----------

  Future<void> saveMaterial(StudyMaterial material) => _write(
    'saveMaterial ${material.id}',
    (userId) => _repository.saveMaterial(userId, material),
  );

  Future<void> deleteMaterial(String materialId) => _write(
    'deleteMaterial $materialId',
    (userId) => _repository.deleteMaterial(userId, materialId),
    failure: CatalogFailure.delete,
    files: _filesOf([?_snapshot.material(materialId)]),
  );

  /// Позначає матеріал відкритим, щоб він з'явився в «Нещодавніх» (FR-08).
  Future<void> markOpened(String materialId) {
    if (_snapshot.material(materialId) == null) return Future.value();
    return _write(
      'markOpened $materialId',
      (userId) => _repository.markOpened(userId, materialId, _clock()),
    );
  }

  /// Додає матеріал до обраного або прибирає з нього (FR-20).
  Future<void> setFavorite(String materialId, {required bool value}) => _write(
    'setFavorite $materialId $value',
    (userId) => _repository.setFavorite(userId, materialId, value: value),
  );

  /// Записує в каталог користувача демонстраційні дані з макетів ЛР2.
  Future<void> importDemoCatalog() => _write(
    'importDemoCatalog',
    (userId) => _repository.importCatalog(userId, MockData.catalog(_clock())),
  );

  /// Шляхи у сховищі файлів [materials] (у демо-файлів шляху немає).
  static List<String> _filesOf(Iterable<StudyMaterial> materials) => [
    for (final material in materials)
      for (final file in material.files)
        if (file.storagePath.isNotEmpty) file.storagePath,
  ];

  /// Виконує запис для поточного користувача. Помилка не передається
  /// далі, а зберігається в [error], щоб екран показав повідомлення.
  /// Після успішного видалення документів видаляються їхні [files].
  Future<void> _write(
    String label,
    Future<void> Function(String userId) write, {
    CatalogFailure failure = CatalogFailure.save,
    List<String> files = const [],
  }) async {
    final userId = _userId;
    if (userId == null) return;
    AppLog.d('catalog', label);
    try {
      await write(userId);
    } catch (error, stack) {
      AppLog.d('catalog', '$label failed: $error');
      _fail(failure, error, stack);
      return;
    }
    AppLog.d('catalog', '$label confirmed by the server');
    final storage = _storage;
    if (storage == null || files.isEmpty) return;
    AppLog.d('storage', 'delete ${files.length} files');
    try {
      await storage.delete(files);
    } catch (error, stack) {
      // Документи вже видалено; файл без документа лише займає місце.
      await _errors?.recordError(error, stack, reason: 'Storage: delete');
    }
  }

  void _fail(CatalogFailure failure, Object error, StackTrace stack) {
    _error = failure;
    _notify();
    _errors?.recordError(error, stack, reason: 'Catalog: ${failure.name}');
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}

/// Операція з каталогом, яка завершилася помилкою.
enum CatalogFailure { load, save, delete }
