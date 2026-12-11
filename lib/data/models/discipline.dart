import 'package:flutter/foundation.dart';

import '../../core/theme/app_colors.dart';
import 'firestore_dates.dart';

/// Іконки, які користувач може обрати для дисципліни (FR-10).
enum DisciplineIcon {
  code,
  database,
  requirements,
  terminal,
  diagram,
  language,
}

/// Дисципліна — верхній рівень групування матеріалів.
@immutable
class Discipline {
  const Discipline({
    required this.id,
    required this.title,
    required this.teacher,
    required this.semester,
    required this.accent,
    required this.icon,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Дисципліна з документа `users/{userId}/disciplines/{id}`.
  factory Discipline.fromMap(String id, Map<String, dynamic> map) {
    return Discipline(
      id: id,
      title: map['title'] as String? ?? '',
      teacher: map['teacher'] as String? ?? '',
      semester: (map['semester'] as num?)?.toInt() ?? 1,
      accent:
          AccentColor.values.asNameMap()[map['color']] ?? AccentColor.indigo,
      icon:
          DisciplineIcon.values.asNameMap()[map['icon']] ?? DisciplineIcon.code,
      createdAt: FirestoreDates.read(map['createdAt']),
      updatedAt: FirestoreDates.read(map['updatedAt']),
    );
  }

  /// Найбільша довжина назви (FR-10).
  static const maxTitleLength = 100;

  final String id;
  final String title;
  final String teacher;
  final int semester;
  final AccentColor accent;
  final DisciplineIcon icon;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Поля документа Firestore. Ідентифікатор — це id документа.
  Map<String, dynamic> toMap() => {
    'title': title,
    'teacher': teacher,
    'semester': semester,
    'color': accent.name,
    'icon': icon.name,
    'createdAt': FirestoreDates.write(createdAt),
    'updatedAt': FirestoreDates.write(updatedAt),
  };
}

/// Тема в межах дисципліни.
@immutable
class Topic {
  const Topic({
    required this.id,
    required this.disciplineId,
    required this.title,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
    this.description = '',
  });

  /// Тема з документа `users/{userId}/topics/{id}`.
  factory Topic.fromMap(String id, Map<String, dynamic> map) {
    return Topic(
      id: id,
      disciplineId: map['disciplineId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      order: (map['order'] as num?)?.toInt() ?? 0,
      createdAt: FirestoreDates.read(map['createdAt']),
      updatedAt: FirestoreDates.read(map['updatedAt']),
    );
  }

  /// Найбільша довжина назви (FR-13).
  static const maxTitleLength = 150;

  final String id;
  final String disciplineId;
  final String title;
  final String description;

  /// Порядковий номер теми в дисципліні (FR-12).
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  Topic copyWith({int? order}) => Topic(
    id: id,
    disciplineId: disciplineId,
    title: title,
    description: description,
    order: order ?? this.order,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  Map<String, dynamic> toMap() => {
    'disciplineId': disciplineId,
    'title': title,
    'description': description,
    'order': order,
    'createdAt': FirestoreDates.write(createdAt),
    'updatedAt': FirestoreDates.write(updatedAt),
  };
}
