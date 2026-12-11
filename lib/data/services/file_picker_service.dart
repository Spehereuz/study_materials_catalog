import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

/// Файл, обраний користувачем на комп'ютері.
@immutable
class PickedFile {
  const PickedFile({
    required this.name,
    required this.sizeBytes,
    required this.readBytes,
  });

  final String name;
  final int sizeBytes;

  /// Вміст читається лише перед завантаженням, щоб не тримати в пам'яті
  /// файли, які не пройшли перевірку.
  final Future<Uint8List> Function() readBytes;
}

/// Системне вікно вибору файлів.
abstract interface class FilePickerService {
  /// Кілька файлів з розширеннями [extensions]; порожній список,
  /// якщо користувач закрив вікно.
  Future<List<PickedFile>> pickFiles(Iterable<String> extensions);

  /// Один файл або `null`.
  Future<PickedFile?> pickFile(Iterable<String> extensions);
}

/// Реалізація через пакет file_picker (NSOpenPanel на macOS). Пісочниця
/// macOS відкриває доступ до обраних файлів завдяки entitlement
/// `com.apple.security.files.user-selected.read-only`.
class SystemFilePickerService implements FilePickerService {
  @override
  Future<List<PickedFile>> pickFiles(Iterable<String> extensions) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions.toList(),
    );
    return [for (final file in files) await _toPicked(file)];
  }

  @override
  Future<PickedFile?> pickFile(Iterable<String> extensions) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: extensions.toList(),
    );
    return file == null ? null : _toPicked(file);
  }

  static Future<PickedFile> _toPicked(PlatformFile file) async => PickedFile(
    name: file.name,
    sizeBytes: file.lengthSync() ?? await file.length() ?? 0,
    readBytes: file.readAsBytes,
  );
}
