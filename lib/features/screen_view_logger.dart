import 'dart:async';

import 'package:flutter/widgets.dart';

import '../app_scope.dart';

/// Реєструє перегляд екрана в аналітиці один раз, коли екран з'являється.
mixin ScreenViewLogger<T extends StatefulWidget> on State<T> {
  /// Назва екрана у звітах аналітики, наприклад `login`.
  String get screenName;

  bool _isLogged = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isLogged) return;
    _isLogged = true;
    unawaited(AppScope.of(context).analytics.logScreenView(screenName));
  }
}
