import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/data/mock/mock_data.dart';
import 'package:study_materials_catalog/data/models/catalog_snapshot.dart';
import 'package:study_materials_catalog/data/repositories/auth_repository.dart';
import 'package:study_materials_catalog/data/repositories/catalog_repository.dart';
import 'package:study_materials_catalog/data/repositories/mock_auth_repository.dart';

void main() {
  late MockAuthRepository auth;

  setUp(() => auth = MockAuthRepository(latency: Duration.zero));

  test('signs in with demo credentials, e-mail is case-insensitive', () async {
    await auth.signIn(
      email: ' VLAD@example.com ',
      password: MockData.demoPassword,
    );

    final user = auth.currentUser!;
    expect(user.id, MockData.demoUserId);
    expect(user.initials, 'ВГ');
    expect(user.firstName, 'Владислав');
  });

  test('rejects a wrong password', () {
    expect(
      auth.signIn(email: MockData.demoEmail, password: 'wrong-pass1'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.error,
          'error',
          AuthError.invalidCredentials,
        ),
      ),
    );
  });

  test('signs up a new account once', () async {
    await auth.signUp(
      name: ' Олена Коваль ',
      email: 'olena@example.com',
      password: 'secret123',
    );
    expect(auth.currentUser?.name, 'Олена Коваль');

    expect(
      auth.signUp(
        name: 'Олена',
        email: 'OLENA@example.com',
        password: 'secret123',
      ),
      throwsA(
        isA<AuthException>().having(
          (e) => e.error,
          'error',
          AuthError.emailAlreadyInUse,
        ),
      ),
    );
  });

  test('changes the password after checking the current one', () async {
    await auth.signIn(
      email: MockData.demoEmail,
      password: MockData.demoPassword,
    );

    await expectLater(
      auth.changePassword(currentPassword: 'nope', newPassword: 'newpass123'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.error,
          'error',
          AuthError.wrongPassword,
        ),
      ),
    );
    await auth.changePassword(
      currentPassword: MockData.demoPassword,
      newPassword: 'newpass123',
    );
    await auth.signOut();
    expect(auth.currentUser, isNull);

    await auth.signIn(email: MockData.demoEmail, password: 'newpass123');
    expect(auth.currentUser?.email, MockData.demoEmail);
  });

  test('sets and removes the profile photo URL', () async {
    await auth.signIn(
      email: MockData.demoEmail,
      password: MockData.demoPassword,
    );

    await auth.updatePhotoUrl('https://example.com/avatar.png');
    expect(auth.currentUser?.photoUrl, 'https://example.com/avatar.png');

    await auth.updatePhotoUrl(null);
    expect(auth.currentUser?.photoUrl, isNull);
    expect(auth.currentUser?.name, MockData.demoUser.name);
  });

  test(
    'demo user gets the mockup catalog, new users get an empty one',
    () async {
      final repository = MockCatalogRepository(latency: Duration.zero);

      final demo = await repository.watch(MockData.demoUser.id).first;
      expect(demo.disciplines, hasLength(6));
      expect(demo.topicCount, 16);
      expect(demo.materialCount, 28);
      expect(demo.recent.first.title, 'Лекція 3. Віджети у Flutter');
      expect(demo.favorites, hasLength(3));

      await auth.signUp(
        name: 'Олена',
        email: 'olena@example.com',
        password: 'secret123',
      );
      expect(
        await repository.watch(auth.currentUser!.id).first,
        CatalogSnapshot.empty,
      );
    },
  );
}
