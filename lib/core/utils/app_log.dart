import 'package:flutter/foundation.dart';

/// Докладні логи для середовища dev (`VERBOSE_LOGGING` у
/// `config/dev.json`). У prod і в тестах вимкнені.
abstract final class AppLog {
  static bool enabled = false;

  /// Рядок у консолі `flutter run`: `[catalog] saveMaterial m-1`.
  static void d(String tag, String message) {
    if (enabled) debugPrint('[$tag] $message');
  }
}
