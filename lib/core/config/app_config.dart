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
    required this.telemetryEnabled,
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
    const telemetryEnabled = bool.fromEnvironment('TELEMETRY_ENABLED');
    return AppConfig(
      environment:
          AppEnvironment.values.asNameMap()[environment] ?? AppEnvironment.dev,
      appName: appName,
      verboseLogging: verboseLogging,
      telemetryEnabled: telemetryEnabled,
    );
  }

  /// Те саме, що `config/dev.json`.
  static const dev = AppConfig(
    environment: AppEnvironment.dev,
    appName: 'Каталог матеріалів DEV',
    verboseLogging: true,
    telemetryEnabled: false,
  );

  /// Те саме, що `config/prod.json`.
  static const prod = AppConfig(
    environment: AppEnvironment.prod,
    appName: 'Каталог навчальних матеріалів',
    verboseLogging: false,
    telemetryEnabled: true,
  );

  final AppEnvironment environment;

  /// Назва застосунку в заголовку вікна.
  final String appName;

  /// Докладні логи роботи з даними в консолі.
  final bool verboseLogging;

  /// Чи збираються Firebase Analytics і Crashlytics.
  final bool telemetryEnabled;

  bool get isDev => environment == AppEnvironment.dev;
}
