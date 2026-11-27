import 'package:flutter/material.dart';

import '../../data/repositories/settings_repository.dart';

/// Стан налаштувань (FR-22). Надається через Provider: MaterialApp
/// перебудовується зі зміною теми, а нові значення одразу зберігаються.
class SettingsController extends ChangeNotifier {
  SettingsController(this._repository) : _settings = _repository.load();

  final SettingsRepository _repository;
  AppSettings _settings;

  ThemeMode get themeMode => _settings.themeMode;
  AppLanguage get language => _settings.language;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == themeMode) return;
    _settings = AppSettings(themeMode: mode, language: language);
    notifyListeners();
    await _repository.saveThemeMode(mode);
  }

  Future<void> setLanguage(AppLanguage value) async {
    if (value == language) return;
    _settings = AppSettings(themeMode: themeMode, language: value);
    notifyListeners();
    await _repository.saveLanguage(value);
  }
}
