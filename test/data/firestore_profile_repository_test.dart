import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/data/repositories/profile_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreProfileRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreProfileRepository(firestore: firestore);
  });

  test('profile is missing until the account is saved', () async {
    expect(await repository.fetch('u-1'), isNull);

    final created = DateTime(2026, 12, 11, 10);
    await repository.saveAccount(
      'u-1',
      name: 'Владислав Гардецький',
      email: 'vlad@example.com',
      avatarUrl: null,
      createdAt: created,
    );
    await pumpEventQueue();

    final profile = await repository.fetch('u-1');
    expect(profile?.name, 'Владислав Гардецький');
    expect(profile?.email, 'vlad@example.com');
    expect(profile?.avatarUrl, isNull);
    expect(profile?.createdAt, created);
  });

  test('each write updates only its own fields', () async {
    final created = DateTime(2026, 12, 2);
    final changed = DateTime(2026, 12, 11);
    await repository.saveAccount(
      'u-1',
      name: 'Олена',
      email: 'olena@example.com',
      avatarUrl: null,
      createdAt: created,
    );
    await repository.saveStudyInfo(
      'u-1',
      institution: 'НУ «Львівська політехніка»',
      group: 'ПЗ-32',
    );
    await repository.savePasswordChangedAt('u-1', changed);
    await repository.saveAccount(
      'u-1',
      name: 'Олена Іваненко',
      email: 'olena@example.com',
      avatarUrl: 'https://example.com/a.png',
    );
    await pumpEventQueue();

    final profile = await repository.fetch('u-1');
    expect(profile?.name, 'Олена Іваненко');
    expect(profile?.avatarUrl, 'https://example.com/a.png');
    expect(profile?.institution, 'НУ «Львівська політехніка»');
    expect(profile?.group, 'ПЗ-32');
    expect(profile?.createdAt, created);
    expect(profile?.passwordChangedAt, changed);
  });
}
