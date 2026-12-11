import 'package:cloud_firestore/cloud_firestore.dart';

/// Перетворення дат між моделями і документами Cloud Firestore,
/// де дати зберігаються як [Timestamp].
abstract final class FirestoreDates {
  /// Дата з поля документа або `null`, якщо поля немає.
  static DateTime? readOptional(Object? value) => switch (value) {
    final Timestamp timestamp => timestamp.toDate(),
    final DateTime date => date,
    _ => null,
  };

  /// Обов'язкова дата. Документи з іншою схемою, де поля немає,
  /// отримують початок епохи замість помилки.
  static DateTime read(Object? value) =>
      readOptional(value) ?? DateTime.fromMillisecondsSinceEpoch(0);

  static Timestamp? write(DateTime? date) =>
      date == null ? null : Timestamp.fromDate(date);
}
