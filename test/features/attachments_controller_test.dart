import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/constants/app_strings.dart';
import 'package:study_materials_catalog/data/models/study_material.dart';
import 'package:study_materials_catalog/features/materials/attachments_controller.dart';

import '../helpers/fake_error_reporter.dart';
import '../helpers/fake_storage.dart';

const _saved = Attachment(
  id: 'f-old',
  name: 'Стара методичка.pdf',
  sizeBytes: 2048,
  storagePath: 'users/u-1/materials/m-1/f-old.pdf',
  url: 'https://storage.test/users/u-1/materials/m-1/f-old.pdf',
);

void main() {
  late FakeFileStorage storage;
  late FakeFilePicker picker;
  late FakeErrorReporter errors;

  AttachmentsController controller({List<Attachment> initial = const []}) =>
      AttachmentsController(
        storage: storage,
        picker: picker,
        userId: 'u-1',
        materialId: 'm-1',
        initial: initial,
        errors: errors,
      );

  setUp(() {
    storage = FakeFileStorage();
    picker = FakeFilePicker();
    errors = FakeErrorReporter();
  });

  test('cancelled picker changes nothing', () async {
    final attachments = controller();
    expect(await attachments.pickAndUpload(), isFalse);
    expect(attachments.files, isEmpty);
  });

  test('closing the form without saving deletes new uploads', () async {
    final attachments = controller(initial: [_saved]);
    picker.next = [FakeFilePicker.file('Схема.png')];
    await attachments.pickAndUpload();
    final uploaded = attachments.files.last;
    expect(uploaded.mimeType, 'image/png');
    expect(uploaded.url, 'https://storage.test/${uploaded.storagePath}');

    await attachments.discard();
    expect(storage.deleted, [uploaded.storagePath]);
  });

  test('saving deletes files removed from the material', () async {
    final attachments = controller(initial: [_saved]);
    picker.next = [FakeFilePicker.file('Нова.docx')];
    await attachments.pickAndUpload();

    attachments.remove(_saved);
    await attachments.commit(keepFiles: true);
    expect(storage.deleted, [_saved.storagePath]);
    expect(attachments.files.single.name, 'Нова.docx');
  });

  test('changing the type away from file deletes all files', () async {
    final attachments = controller(initial: [_saved]);
    picker.next = [FakeFilePicker.file('Нова.docx')];
    await attachments.pickAndUpload();

    await attachments.commit(keepFiles: false);
    expect(storage.deleted, hasLength(2));
    expect(storage.files, isEmpty);
  });

  test('at most 10 files are kept', () async {
    final attachments = controller(initial: [_saved]);
    picker.next = [
      for (var i = 1; i <= 12; i++) FakeFilePicker.file('Файл $i.txt'),
    ];
    await attachments.pickAndUpload();

    expect(attachments.files, hasLength(StudyMaterial.maxFiles));
    expect(attachments.canAddMore, isFalse);
    expect(attachments.message, AppStrings.tooManyFiles(10));
  });

  test('failed upload is reported and shown', () async {
    final attachments = controller();
    storage.failNextUpload = Exception('network');
    picker.next = [FakeFilePicker.file('Лекція.pdf')];
    await attachments.pickAndUpload();

    expect(attachments.files, isEmpty);
    expect(attachments.isUploading, isFalse);
    expect(attachments.message, AppStrings.uploadFailed('Лекція.pdf'));
    expect(errors.errors.single.$2, 'Storage: upload');
  });
}
