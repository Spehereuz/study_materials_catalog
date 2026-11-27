import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../data/services/error_reporter.dart';
import '../data/services/analytics_service.dart';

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
    unawaited(context.read<AnalyticsService>().logScreenView(screenName));
    unawaited(context.read<ErrorReporter>().log('screen: $screenName'));
  }
}
