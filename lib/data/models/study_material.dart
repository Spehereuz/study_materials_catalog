import 'package:flutter/foundation.dart';

/// Тип матеріалу: конспект, посилання або файл.
enum StudyMaterialType { note, link, file }

/// Файл, прикріплений до матеріалу типу «Файл» (FR-19).
@immutable
class Attachment {
  const Attachment({required this.name, required this.sizeBytes});

  final String name;
  final int sizeBytes;

  /// Розширення у верхньому регістрі: «PDF», «DOCX».
  String get extension {
    final dot = name.lastIndexOf('.');
    return dot == -1 ? '' : name.substring(dot + 1).toUpperCase();
  }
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
}
