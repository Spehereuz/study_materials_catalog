import 'package:flutter/foundation.dart';

/// Середовище, з яким зібрано застосунок.
enum AppEnvironment { dev, prod }

/// Конфігурація середовища (dev або prod). Значення задаються під час
/// збирання з файлу `config/<середовище>.json`:
///
/// ```sh
/// flutter run -d macos --dart-define-from-file=config/dev.json
/// flutter build macos --dart-define-from-file=config/prod.json
/// ```
///
/// Без файлу застосунок запускається як dev, щоб тестові дії випадково
/// не потрапили в аналітику.
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appName,
    required this.verboseLogging,
    required this.analyticsEnabled,
  });

  /// Значення, передані через `--dart-define-from-file`.
  factory AppConfig.fromEnvironment() {
    const environment = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    const appName = String.fromEnvironment(
      'APP_NAME',
      defaultValue: 'Каталог матеріалів DEV',
    );
    const verboseLogging = bool.fromEnvironment(
      'VERBOSE_LOGGING',
      defaultValue: true,
    );
    const analyticsEnabled = bool.fromEnvironment('ANALYTICS_ENABLED');
    return AppConfig(
      environment:
          AppEnvironment.values.asNameMap()[environment] ?? AppEnvironment.dev,
      appName: appName,
      verboseLogging: verboseLogging,
      analyticsEnabled: analyticsEnabled,
    );
  }

  /// Те саме, що `config/dev.json`.
  static const dev = AppConfig(
    environment: AppEnvironment.dev,
    appName: 'Каталог матеріалів DEV',
    verboseLogging: true,
    analyticsEnabled: false,
  );

  /// Те саме, що `config/prod.json`.
  static const prod = AppConfig(
    environment: AppEnvironment.prod,
    appName: 'Каталог навчальних матеріалів',
    verboseLogging: false,
    analyticsEnabled: true,
  );

  final AppEnvironment environment;

  /// Назва застосунку в заголовку вікна.
  final String appName;

  /// Докладні логи роботи з даними в консолі.
  final bool verboseLogging;

  /// Чи збирає Firebase Analytics події. Crashlytics працює в обох
  /// середовищах, щоб у dev можна було перевіряти звіти про помилки.
  final bool analyticsEnabled;

  bool get isDev => environment == AppEnvironment.dev;
}
