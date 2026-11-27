import 'package:study_materials_catalog/data/services/error_reporter.dart';

/// Запам'ятовує звіти про помилки замість надсилання до Crashlytics.
class FakeErrorReporter implements ErrorReporter {
  final errors = <(Object error, String? reason, bool fatal)>[];
  final logs = <String>[];

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) async => errors.add((error, reason, fatal));

  @override
  Future<void> log(String message) async => logs.add(message);

  @override
  Future<void> setUserId(String userId) async {}
}
