import 'dart:typed_data';

import 'package:study_materials_catalog/data/repositories/file_storage_repository.dart';
import 'package:study_materials_catalog/data/services/file_picker_service.dart';
import 'package:study_materials_catalog/data/services/link_opener.dart';

/// Сховище в пам'яті: запам'ятовує завантажені й видалені файли.
class FakeFileStorage implements FileStorageRepository {
  final files = <String, String>{};
  final deleted = <String>[];

  /// Помилка, з якою завершиться наступне завантаження.
  Object? failNextUpload;

  @override
  Future<String> upload(
    String path,
    Uint8List bytes, {
    required String contentType,
    bool overwrite = false,
  }) async {
    final error = failNextUpload;
    if (error != null) {
      failNextUpload = null;
      throw error;
    }
    files[path] = contentType;
    return 'https://storage.test/$path';
  }

  @override
  Future<void> delete(List<String> paths) async {
    for (final path in paths) {
      files.remove(path);
    }
    deleted.addAll(paths);
  }
}

/// Вікно вибору файлів, яке «обирає» заздалегідь задані файли.
class FakeFilePicker implements FilePickerService {
  var next = <PickedFile>[];
  Iterable<String>? lastExtensions;

  static PickedFile file(String name, {int sizeBytes = 1024}) => PickedFile(
    name: name,
    sizeBytes: sizeBytes,
    readBytes: () async => Uint8List(4),
  );

  @override
  Future<List<PickedFile>> pickFiles(Iterable<String> extensions) async {
    lastExtensions = extensions;
    final picked = next;
    next = [];
    return picked;
  }

  @override
  Future<PickedFile?> pickFile(Iterable<String> extensions) async =>
      (await pickFiles(extensions)).firstOrNull;
}

/// Запам'ятовує відкриті посилання замість запуску браузера.
class FakeLinkOpener implements LinkOpener {
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return true;
  }
}
