import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/theme/app_colors.dart';
import 'package:study_materials_catalog/data/models/discipline.dart';
import 'package:study_materials_catalog/data/models/study_material.dart';

void main() {
  final created = DateTime(2026, 12, 1, 9, 30);
  final updated = DateTime(2026, 12, 11, 14, 5);

  test('discipline survives a round trip through a document', () {
    final discipline = Discipline(
      id: 'd-1',
      title: 'Бази даних',
      teacher: 'Коваленко С. М.',
      semester: 5,
      accent: AccentColor.teal,
      icon: DisciplineIcon.database,
      createdAt: created,
      updatedAt: updated,
    );

    final map = discipline.toMap();
    expect(map['color'], 'teal');
    expect(map['icon'], 'database');
    expect(map['updatedAt'], Timestamp.fromDate(updated));

    final restored = Discipline.fromMap('d-1', map);
    expect(restored.title, discipline.title);
    expect(restored.semester, 5);
    expect(restored.accent, AccentColor.teal);
    expect(restored.icon, DisciplineIcon.database);
    expect(restored.createdAt, created);
    expect(restored.updatedAt, updated);
  });

  test('topic keeps its discipline and order', () {
    final topic = Topic(
      id: 't-1',
      disciplineId: 'd-1',
      title: 'Нормалізація',
      description: '1НФ–3НФ',
      order: 3,
      createdAt: created,
      updatedAt: updated,
    );

    final restored = Topic.fromMap('t-1', topic.toMap());
    expect(restored.disciplineId, 'd-1');
    expect(restored.title, 'Нормалізація');
    expect(restored.description, '1НФ–3НФ');
    expect(restored.order, 3);
    expect(restored.updatedAt, updated);
  });

  test('material keeps its files, tags and dates', () {
    final material = StudyMaterial(
      id: 'm-1',
      disciplineId: 'd-1',
      topicId: 't-1',
      type: StudyMaterialType.file,
      title: 'Методичка',
      files: [
        Attachment(
          id: 'f-1',
          name: 'lab.pdf',
          mimeType: 'application/pdf',
          sizeBytes: 1024,
          storagePath: 'users/u/materials/m-1/f-1-lab.pdf',
          url: 'https://example.com/lab.pdf',
          uploadedAt: updated,
        ),
      ],
      tags: const ['лабораторна', 'sql'],
      createdAt: created,
      updatedAt: updated,
      isFavorite: true,
    );

    final map = material.toMap();
    expect(map['type'], 'file');
    expect(map['lastOpenedAt'], isNull);
    expect((map['files'] as List).single, containsPair('fileName', 'lab.pdf'));

    final restored = StudyMaterial.fromMap('m-1', map);
    expect(restored.type, StudyMaterialType.file);
    expect(restored.tags, ['лабораторна', 'sql']);
    expect(restored.isFavorite, isTrue);
    expect(restored.lastOpenedAt, isNull);
    final file = restored.files.single;
    expect(file.id, 'f-1');
    expect(file.extension, 'PDF');
    expect(file.storagePath, 'users/u/materials/m-1/f-1-lab.pdf');
    expect(file.isUploaded, isTrue);
    expect(file.uploadedAt, updated);
  });

  test('documents with missing fields get safe defaults', () {
    final material = StudyMaterial.fromMap('m-2', const {'title': 'Без полів'});
    expect(material.type, StudyMaterialType.note);
    expect(material.files, isEmpty);
    expect(material.tags, isEmpty);
    expect(material.isFavorite, isFalse);
  });
}
