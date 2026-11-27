import 'dart:async';

import 'package:flutter/widgets.dart';

import '../app_scope.dart';

/// Реєструє перегляд екрана в аналітиці один раз, коли екран з'являється,
/// і додає його до журналу Crashlytics, щоб у звіті було видно шлях
/// користувача до помилки.
mixin ScreenViewLogger<T extends StatefulWidget> on State<T> {
  /// Назва екрана у звітах аналітики, наприклад `login`.
  String get screenName;

  bool _isLogged = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isLogged) return;
    _isLogged = true;
    final scope = AppScope.of(context);
    unawaited(scope.analytics.logScreenView(screenName));
    unawaited(scope.errors.log('screen: $screenName'));
  }
}
