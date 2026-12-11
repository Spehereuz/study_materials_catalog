/// Типи й обмеження файлів, які можна завантажити у сховище (ЛР2):
/// файли матеріалів (FR-19) і фото профілю (FR-06).
abstract final class FileTypes {
  /// Розширення файлів матеріалів і їхні MIME-типи.
  static const materialTypes = {
    'pdf': 'application/pdf',
    'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'pptx': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'txt': 'text/plain',
    'png': 'image/png',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'zip': 'application/zip',
  };

  /// Розширення фото профілю.
  static const imageTypes = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
  };

  static const maxMaterialFileBytes = 25 * 1024 * 1024;
  static const maxMaterialFileMb = 25;
  static const maxAvatarBytes = 5 * 1024 * 1024;
  static const maxAvatarMb = 5;

  /// Розширення в нижньому регістрі без крапки: «Звіт.PDF» → «pdf».
  static String extensionOf(String name) {
    final dot = name.lastIndexOf('.');
    return dot == -1 ? '' : name.substring(dot + 1).toLowerCase();
  }
}
