import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Звіти про помилки й збої. Екрани й репозиторії не залежать від
/// конкретного сервісу, тож Crashlytics можна замінити (наприклад, на Sentry).
abstract interface class ErrorReporter {
  /// Реєструє помилку. Нефатальна ([fatal] = `false`) — застосунок її
  /// обробив і працює далі; фатальна позначається як збій у звітах.
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  });

  /// Додає діагностичне повідомлення до журналу наступного звіту.
  /// Сам по собі звіт не створює.
  Future<void> log(String message);

  /// Прив'язує звіти до uid користувача; порожній рядок після виходу.
  Future<void> setUserId(String userId);
}

/// Реалізація через Firebase Crashlytics.
class CrashlyticsErrorReporter implements ErrorReporter {
  CrashlyticsErrorReporter({FirebaseCrashlytics? crashlytics})
    : _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  final FirebaseCrashlytics _crashlytics;

  /// Перехоплює необроблені помилки Flutter і Dart як фатальні:
  /// [FlutterError.onError] — помилки, які зловив фреймворк (побудова,
  /// розмітка, обробники натискань), [PlatformDispatcher.onError] —
  /// асинхронні помилки кореневого ізоляту поза фреймворком.
  void handleUncaughtErrors() {
    FlutterError.onError = _crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) => _crashlytics.recordError(error, stack, reason: reason, fatal: fatal);

  @override
  Future<void> log(String message) => _crashlytics.log(message);

  /// Позначає звіти середовищем (dev або prod), щоб їх можна було
  /// відфільтрувати в консолі Crashlytics.
  Future<void> setEnvironment(String environment) =>
      _crashlytics.setCustomKey('environment', environment);

  @override
  Future<void> setUserId(String userId) =>
      _crashlytics.setUserIdentifier(userId);
}
