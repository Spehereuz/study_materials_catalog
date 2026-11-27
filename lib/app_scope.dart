import 'package:flutter/widgets.dart';

import 'data/repositories/auth_repository.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/services/analytics_service.dart';
import 'data/services/error_reporter.dart';

/// Надає сервіси застосунку всьому дереву віджетів.
/// Реалізації підставляються в `main.dart` (Firebase), а в тестах — заглушки.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.auth,
    required this.catalog,
    required this.analytics,
    required this.errors,
    required super.child,
  });

  final AuthRepository auth;
  final CatalogRepository catalog;
  final AnalyticsService analytics;
  final ErrorReporter errors;

  static AppScope of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope не знайдено в дереві віджетів');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      auth != oldWidget.auth ||
      catalog != oldWidget.catalog ||
      analytics != oldWidget.analytics ||
      errors != oldWidget.errors;
}
