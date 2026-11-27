import 'package:flutter/foundation.dart';

import '../../core/theme/app_colors.dart';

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
    required this.updatedAt,
  });

  /// Найбільша довжина назви (FR-10).
  static const maxTitleLength = 100;

  final String id;
  final String title;
  final String teacher;
  final int semester;
  final AccentColor accent;
  final DisciplineIcon icon;
  final DateTime updatedAt;
}

/// Тема в межах дисципліни.
@immutable
class Topic {
  const Topic({
    required this.id,
    required this.disciplineId,
    required this.title,
    required this.order,
    this.description = '',
  });

  /// Найбільша довжина назви (FR-13).
  static const maxTitleLength = 150;

  final String id;
  final String disciplineId;
  final String title;
  final String description;

  /// Порядковий номер теми в дисципліні (FR-12).
  final int order;

  Topic copyWith({int? order}) => Topic(
    id: id,
    disciplineId: disciplineId,
    title: title,
    description: description,
    order: order ?? this.order,
  );
}
