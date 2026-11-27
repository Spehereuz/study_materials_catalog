import 'package:study_materials_catalog/data/services/analytics_service.dart';

/// Запам'ятовує події аналітики замість надсилання до Firebase.
class FakeAnalytics implements AnalyticsService {
  /// Події у форматі `назва` або `назва:значення`, наприклад `login:google`.
  final events = <String>[];
  String? userId;

  @override
  Future<void> logScreenView(String screenName) async =>
      events.add('screen:$screenName');

  @override
  Future<void> logLogin(String method) async => events.add('login:$method');

  @override
  Future<void> logSignUp(String method) async => events.add('sign_up:$method');

  @override
  Future<void> logEvent(String name, [Map<String, Object>? parameters]) async =>
      events.add(name);

  @override
  Future<void> setUserId(String? userId) async => this.userId = userId;
}
