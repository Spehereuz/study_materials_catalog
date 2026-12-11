import 'package:flutter/foundation.dart';

import 'firestore_dates.dart';

/// Тип матеріалу: конспект, посилання або файл.
enum StudyMaterialType { note, link, file }

/// Файл, прикріплений до матеріалу типу «Файл» (FR-19). Сам файл лежить
/// у хмарному сховищі за шляхом [storagePath], а в документі матеріалу
/// зберігається лише цей опис.
@immutable
class Attachment {
  const Attachment({
    required this.name,
    required this.sizeBytes,
    this.id = '',
    this.mimeType = '',
    this.storagePath = '',
    this.url = '',
    this.uploadedAt,
  });

  /// Елемент масиву `files[]` документа матеріалу.
  factory Attachment.fromMap(Map<String, dynamic> map) {
    return Attachment(
      id: map['fileId'] as String? ?? '',
      name: map['fileName'] as String? ?? '',
      mimeType: map['mimeType'] as String? ?? '',
      sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
      storagePath: map['storagePath'] as String? ?? '',
      url: map['url'] as String? ?? '',
      uploadedAt: FirestoreDates.readOptional(map['uploadedAt']),
    );
  }

  final String id;
  final String name;
  final String mimeType;
  final int sizeBytes;

  /// Шлях до файлу в сховищі; порожній у демонстраційних файлах.
  final String storagePath;

  /// Посилання для завантаження файлу.
  final String url;
  final DateTime? uploadedAt;

  /// Чи є файл у сховищі, тобто чи його можна відкрити.
  bool get isUploaded => url.isNotEmpty;

  /// Розширення у верхньому регістрі: «PDF», «DOCX».
  String get extension {
    final dot = name.lastIndexOf('.');
    return dot == -1 ? '' : name.substring(dot + 1).toUpperCase();
  }

  Map<String, dynamic> toMap() => {
    'fileId': id,
    'fileName': name,
    'mimeType': mimeType,
    'sizeBytes': sizeBytes,
    'storagePath': storagePath,
    'url': url,
    'uploadedAt': FirestoreDates.write(uploadedAt),
  };
}

/// Матеріал — основна одиниця навчального вмісту.
@immutable
class StudyMaterial {
  const StudyMaterial({
    required this.id,
    required this.disciplineId,
    required this.topicId,
    required this.type,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.content = '',
    this.url = '',
    this.linkDescription = '',
    this.files = const [],
    this.tags = const [],
    this.lastOpenedAt,
    this.isFavorite = false,
  });

  /// Матеріал з документа `users/{userId}/materials/{id}`.
  factory StudyMaterial.fromMap(String id, Map<String, dynamic> map) {
    return StudyMaterial(
      id: id,
      disciplineId: map['disciplineId'] as String? ?? '',
      topicId: map['topicId'] as String? ?? '',
      type:
          StudyMaterialType.values.asNameMap()[map['type']] ??
          StudyMaterialType.note,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      url: map['url'] as String? ?? '',
      linkDescription: map['linkDescription'] as String? ?? '',
      files: [
        for (final file in map['files'] as List? ?? const [])
          Attachment.fromMap(Map<String, dynamic>.from(file as Map)),
      ],
      tags: List<String>.from(map['tags'] as List? ?? const []),
      createdAt: FirestoreDates.read(map['createdAt']),
      updatedAt: FirestoreDates.read(map['updatedAt']),
      lastOpenedAt: FirestoreDates.readOptional(map['lastOpenedAt']),
      isFavorite: map['isFavorite'] as bool? ?? false,
    );
  }

  /// Найбільша довжина заголовка (FR-17).
  static const maxTitleLength = 200;

  /// Найбільша кількість файлів у матеріалі (FR-19).
  static const maxFiles = 10;

  final String id;
  final String disciplineId;
  final String topicId;
  final StudyMaterialType type;
  final String title;

  /// Текст конспекту у форматі Markdown.
  final String content;
  final String url;
  final String linkDescription;
  final List<Attachment> files;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastOpenedAt;
  final bool isFavorite;

  StudyMaterial copyWith({bool? isFavorite, DateTime? lastOpenedAt}) {
    return StudyMaterial(
      id: id,
      disciplineId: disciplineId,
      topicId: topicId,
      type: type,
      title: title,
      content: content,
      url: url,
      linkDescription: linkDescription,
      files: files,
      tags: tags,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  /// Поля документа Firestore. Ідентифікатор — це id документа.
  Map<String, dynamic> toMap() => {
    'topicId': topicId,
    'disciplineId': disciplineId,
    'type': type.name,
    'title': title,
    'content': content,
    'url': url,
    'linkDescription': linkDescription,
    'files': [for (final file in files) file.toMap()],
    'tags': tags,
    'isFavorite': isFavorite,
    'createdAt': FirestoreDates.write(createdAt),
    'updatedAt': FirestoreDates.write(updatedAt),
    'lastOpenedAt': FirestoreDates.write(lastOpenedAt),
  };
}
