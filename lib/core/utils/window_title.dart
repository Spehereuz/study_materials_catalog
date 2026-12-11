import 'package:flutter/services.dart';

/// Заголовок вікна macOS. `MaterialApp.title` на macOS його не змінює
/// (вікно бере `CFBundleDisplayName`), тому заголовок встановлює
/// `MainFlutterWindow` через канал `study_materials_catalog/window`.
abstract final class WindowTitle {
  static const channel = MethodChannel('study_materials_catalog/window');

  static Future<void> set(String title) async {
    try {
      await channel.invokeMethod<void>('setTitle', title);
    } on MissingPluginException {
      // Інша платформа або тести без нативного вікна.
    } on PlatformException {
      // Заголовок лише декоративний, застосунок працює й без нього.
    }
  }
}
