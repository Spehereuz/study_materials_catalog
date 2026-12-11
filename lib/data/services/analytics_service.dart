import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import '../../core/utils/app_log.dart';

/// Назви власних подій аналітики та їхніх параметрів.
abstract final class AnalyticsEvents {
  static const passwordResetRequested = 'password_reset_requested';
  static const passwordChanged = 'password_changed';
  static const passwordSet = 'password_set';
  static const profileUpdated = 'profile_updated';
  static const profilePhotoChanged = 'profile_photo_changed';
  static const profilePhotoRemoved = 'profile_photo_removed';
  static const signInMethodLinked = 'sign_in_method_linked';
  static const favoriteToggled = 'favorite_toggled';
  static const signOut = 'sign_out';

  static const paramMethod = 'method';
  static const paramSource = 'source';
  static const paramMaterialId = 'material_id';
  static const paramFavorite = 'is_favorite';

  static const methodPassword = 'password';
  static const methodGoogle = 'google';
  static const sourcePreset = 'preset';
  static const sourceCustom = 'custom';
  static const sourceUpload = 'upload';
}

/// Аналітика дій користувача. Екрани не залежать від конкретного сервісу,
/// тож за потреби Firebase Analytics можна замінити (наприклад, на Aptabase).
abstract interface class AnalyticsService {
  Future<void> logScreenView(String screenName);

  /// Рекомендована подія `login`.
  Future<void> logLogin(String method);

  /// Рекомендована подія `sign_up`.
  Future<void> logSignUp(String method);

  Future<void> logEvent(String name, [Map<String, Object>? parameters]);

  /// Прив'язує події до uid користувача; `null` після виходу.
  Future<void> setUserId(String? userId);
}

/// Реалізація через Firebase Analytics. Помилки аналітики не мають
/// заважати роботі застосунку, тому вони лише пишуться в консоль.
class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService({FirebaseAnalytics? analytics})
    : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  @override
  Future<void> logScreenView(String screenName) {
    AppLog.d('analytics', 'screen_view $screenName');
    return _safely(
      () => _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenName,
      ),
    );
  }

  @override
  Future<void> logLogin(String method) =>
      _safely(() => _analytics.logLogin(loginMethod: method));

  @override
  Future<void> logSignUp(String method) =>
      _safely(() => _analytics.logSignUp(signUpMethod: method));

  @override
  Future<void> logEvent(String name, [Map<String, Object>? parameters]) {
    AppLog.d('analytics', '$name ${parameters ?? const {}}');
    return _safely(
      () => _analytics.logEvent(name: name, parameters: parameters),
    );
  }

  /// У dev збір аналітики вимкнено, щоб тестові дії не потрапляли
  /// у статистику (`ANALYTICS_ENABLED`).
  Future<void> setCollectionEnabled(bool enabled) =>
      _safely(() => _analytics.setAnalyticsCollectionEnabled(enabled));

  @override
  Future<void> setUserId(String? userId) =>
      _safely(() => _analytics.setUserId(id: userId));

  static Future<void> _safely(Future<void> Function() call) async {
    try {
      await call();
    } on Exception catch (e) {
      debugPrint('Analytics: $e');
    }
  }
}
