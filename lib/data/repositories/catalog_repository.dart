import '../mock/mock_data.dart';
import '../models/catalog_snapshot.dart';
import '../models/user_profile.dart';

/// Джерело даних каталогу (дисципліни, теми, матеріали).
abstract interface class CatalogRepository {
  Future<CatalogSnapshot> fetch(UserProfile user);

  Future<void> setFavorite(String materialId, {required bool value});
}

/// Заглушка з hardcoded-даними до інтеграції з Cloud Firestore:
/// демо-користувач отримує каталог з макетів, інші — порожній каталог.
class MockCatalogRepository implements CatalogRepository {
  /// [demoForAllUsers] показує каталог з макетів будь-якому користувачу,
  /// зокрема обліковим записам Firebase.
  MockCatalogRepository({
    this.latency = const Duration(milliseconds: 400),
    this.demoForAllUsers = false,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration latency;
  final bool demoForAllUsers;
  final DateTime Function() _clock;

  @override
  Future<CatalogSnapshot> fetch(UserProfile user) async {
    await _simulateNetwork();
    if (!demoForAllUsers && user.id != MockData.demoUserId) {
      return CatalogSnapshot.empty;
    }
    return MockData.catalog(_clock());
  }

  @override
  Future<void> setFavorite(String materialId, {required bool value}) =>
      _simulateNetwork();

  Future<void> _simulateNetwork() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);
}
