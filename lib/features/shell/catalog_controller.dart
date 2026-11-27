import 'package:flutter/foundation.dart';

import '../../data/models/catalog_snapshot.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/catalog_repository.dart';

/// Стан каталогу для головного вікна: завантаження і позначки «Обране».
/// Надається всьому застосунку через Provider (ChangeNotifierProxyProvider).
class CatalogController extends ChangeNotifier {
  CatalogController(this._repository);

  final CatalogRepository _repository;
  CatalogSnapshot _snapshot = CatalogSnapshot.empty;
  bool _isLoading = false;
  bool _isDisposed = false;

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

  /// Позначка оновлюється в інтерфейсі одразу, без очікування сервера.
  Future<void> setFavorite(String materialId, {required bool value}) async {
    _snapshot = _snapshot.withFavorite(materialId, value: value);
    _notify();
    await _repository.setFavorite(materialId, value: value);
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
