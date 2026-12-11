import 'package:flutter/foundation.dart';

import 'discipline.dart';
import 'study_material.dart';

/// Стан синхронізації каталогу з Cloud Firestore (FR-23).
enum SyncStatus {
  /// Усі зміни збережено на сервері.
  synced,

  /// Є локальні зміни, які ще не підтвердив сервер.
  pending,

  /// Дані взято з локального кешу, бо немає зв'язку із сервером.
  offline,
}

/// Знімок каталогу користувача: дисципліни, теми й матеріали.
/// Незмінний: кожна зміна каталогу створює новий знімок.
@immutable
class CatalogSnapshot {
  const CatalogSnapshot({
    required this.disciplines,
    required this.topics,
    required this.materials,
    this.syncStatus = SyncStatus.synced,
  });

  static const empty = CatalogSnapshot(
    disciplines: [],
    topics: [],
    materials: [],
  );

  /// Кількість нещодавніх матеріалів на головному екрані (FR-08).
  static const recentLimit = 10;

  final List<Discipline> disciplines;
  final List<Topic> topics;
  final List<StudyMaterial> materials;
  final SyncStatus syncStatus;

  bool get isEmpty => disciplines.isEmpty;

  int get topicCount => topics.length;

  int get materialCount => materials.length;

  Discipline? discipline(String id) =>
      disciplines.where((d) => d.id == id).firstOrNull;

  Topic? topic(String id) => topics.where((t) => t.id == id).firstOrNull;

  StudyMaterial? material(String id) =>
      materials.where((m) => m.id == id).firstOrNull;

  /// Теми дисципліни в заданому порядку (FR-12).
  List<Topic> topicsOf(String disciplineId) =>
      topics.where((t) => t.disciplineId == disciplineId).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

  List<StudyMaterial> materialsOfTopic(String topicId) =>
      materials.where((m) => m.topicId == topicId).toList();

  int topicCountOf(String disciplineId) =>
      topics.where((t) => t.disciplineId == disciplineId).length;

  int materialCountOf(String disciplineId) =>
      materials.where((m) => m.disciplineId == disciplineId).length;

  /// Нещодавно відкриті матеріали, від найновішого.
  List<StudyMaterial> get recent {
    final opened = materials.where((m) => m.lastOpenedAt != null).toList()
      ..sort((a, b) => b.lastOpenedAt!.compareTo(a.lastOpenedAt!));
    return opened.take(recentLimit).toList();
  }

  List<StudyMaterial> get favorites =>
      materials.where((m) => m.isFavorite).toList();

  Discipline? disciplineOf(StudyMaterial material) =>
      discipline(material.disciplineId);

  Topic? topicOf(StudyMaterial material) => topic(material.topicId);

  CatalogSnapshot copyWith({
    List<Discipline>? disciplines,
    List<Topic>? topics,
    List<StudyMaterial>? materials,
    SyncStatus? syncStatus,
  }) {
    return CatalogSnapshot(
      disciplines: disciplines ?? this.disciplines,
      topics: topics ?? this.topics,
      materials: materials ?? this.materials,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  CatalogSnapshot withFavorite(String materialId, {required bool value}) {
    return copyWith(
      materials: [
        for (final m in materials)
          m.id == materialId ? m.copyWith(isFavorite: value) : m,
      ],
    );
  }
}
