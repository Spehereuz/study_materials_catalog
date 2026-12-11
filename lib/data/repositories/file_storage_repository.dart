import 'dart:typed_data';

import 'package:supabase/supabase.dart';

/// Хмарне сховище файлів: файли матеріалів (FR-19) і фото профілю (FR-06).
abstract interface class FileStorageRepository {
  /// Завантажує [bytes] за шляхом [path] і повертає посилання на файл.
  /// [overwrite] замінює наявний файл з тим самим шляхом.
  Future<String> upload(
    String path,
    Uint8List bytes, {
    required String contentType,
    bool overwrite = false,
  });

  /// Видаляє файли; відсутні файли пропускаються.
  Future<void> delete(List<String> paths);
}

/// Шляхи файлів у сховищі за моделлю даних ЛР2. Сховище приймає лише
/// латинські символи в шляхах, тому файл називається за своїм id,
/// а оригінальна назва зберігається в Firestore.
abstract final class StoragePaths {
  static String materialFile(
    String userId,
    String materialId,
    String fileId,
    String extension,
  ) =>
      'users/$userId/materials/$materialId/'
      '$fileId${extension.isEmpty ? '' : '.$extension'}';

  static String avatar(String userId, String extension) =>
      'users/$userId/avatar.$extension';

  /// Усі можливі шляхи фото профілю, щоб прибрати попереднє.
  static List<String> avatars(String userId) => [
    avatar(userId, 'jpg'),
    avatar(userId, 'png'),
  ];
}

/// Реалізація через Supabase Storage. Bucket публічний: посилання
/// на файл відкривається без автентифікації, а політики доступу
/// дозволяють змінювати лише файли в папці `users/` (див.
/// `supabase/storage.sql`).
class SupabaseFileStorageRepository implements FileStorageRepository {
  SupabaseFileStorageRepository(SupabaseStorageClient storage, String bucket)
    : _bucket = storage.from(bucket);

  final StorageFileApi _bucket;

  @override
  Future<String> upload(
    String path,
    Uint8List bytes, {
    required String contentType,
    bool overwrite = false,
  }) async {
    await _bucket.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType, upsert: overwrite),
    );
    return _bucket.getPublicUrl(path);
  }

  @override
  Future<void> delete(List<String> paths) async {
    if (paths.isEmpty) return;
    await _bucket.remove(paths);
  }
}
