import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:study_materials_catalog/data/repositories/settings_repository.dart';
import 'package:study_materials_catalog/features/settings/settings_controller.dart';

void main() {
  test('defaults to the system theme and Ukrainian', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = SharedPreferencesSettingsRepository(
      await SharedPreferences.getInstance(),
    );

    final settings = repository.load();
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.language, AppLanguage.uk);
  });

  test('saved settings are restored on the next launch', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = SettingsController(
      SharedPreferencesSettingsRepository(
        await SharedPreferences.getInstance(),
      ),
    );
    await controller.setThemeMode(ThemeMode.dark);
    await controller.setLanguage(AppLanguage.en);

    // Новий екземпляр читає ті самі SharedPreferences, як після перезапуску.
    final restored = SettingsController(
      SharedPreferencesSettingsRepository(
        await SharedPreferences.getInstance(),
      ),
    );
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.language, AppLanguage.en);
  });

  test('unknown stored values fall back to defaults', () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesSettingsRepository.themeModeKey: 'sepia',
    });
    final repository = SharedPreferencesSettingsRepository(
      await SharedPreferences.getInstance(),
    );

    expect(repository.load().themeMode, ThemeMode.system);
  });
}
