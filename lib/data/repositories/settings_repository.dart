import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Мова інтерфейсу (FR-22).
enum AppLanguage {
  uk('Українська'),
  en('English');

  const AppLanguage(this.label);

  final String label;
}

/// Налаштування інтерфейсу на цьому пристрої (FR-22).
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.language = AppLanguage.uk,
  });

  final ThemeMode themeMode;
  final AppLanguage language;
}

/// Сховище налаштувань. За ЛР2 вони зберігаються локально на пристрої.
abstract interface class SettingsRepository {
  AppSettings load();

  Future<void> saveThemeMode(ThemeMode mode);

  Future<void> saveLanguage(AppLanguage language);
}

/// Налаштування в SharedPreferences: пари ключ-значення, які зберігаються
/// між запусками застосунку (на macOS — у NSUserDefaults).
class SharedPreferencesSettingsRepository implements SettingsRepository {
  SharedPreferencesSettingsRepository(this._prefs);

  static const themeModeKey = 'theme_mode';
  static const languageKey = 'language';

  final SharedPreferences _prefs;

  @override
  AppSettings load() {
    return AppSettings(
      themeMode: _byName(
        ThemeMode.values,
        _prefs.getString(themeModeKey),
        ThemeMode.system,
      ),
      language: _byName(
        AppLanguage.values,
        _prefs.getString(languageKey),
        AppLanguage.uk,
      ),
    );
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(themeModeKey, mode.name);

  @override
  Future<void> saveLanguage(AppLanguage language) =>
      _prefs.setString(languageKey, language.name);

  /// Значення переліку за збереженою назвою або [fallback], якщо ключа
  /// немає чи значення застаріло.
  static T _byName<T extends Enum>(List<T> values, String? name, T fallback) =>
      values.where((value) => value.name == name).firstOrNull ?? fallback;
}
