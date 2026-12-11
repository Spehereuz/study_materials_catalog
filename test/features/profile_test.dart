import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/constants/app_avatars.dart';
import 'package:study_materials_catalog/core/constants/app_strings.dart';
import 'package:study_materials_catalog/data/mock/mock_data.dart';
import 'package:study_materials_catalog/data/repositories/auth_repository.dart';
import 'package:study_materials_catalog/data/services/file_picker_service.dart';
import 'package:study_materials_catalog/features/auth/login_screen.dart';
import 'package:study_materials_catalog/features/profile/profile_screen.dart';
import 'package:study_materials_catalog/features/profile/widgets/change_photo_dialog.dart';

import '../helpers/fake_storage.dart';
import '../helpers/pump_app.dart';

/// Прозорий PNG 1×1 замість зображень з мережі, недоступної в тестах.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

ImageProvider _fakeImage(String url) =>
    MemoryImage(url.contains('broken') ? Uint8List(0) : _pixel);

void _openPhotoDialog(WidgetTester tester) {
  showChangePhotoDialog(
    tester.element(find.byType(ProfileScreen)),
    imageFor: _fakeImage,
  );
}

/// Декодування зображень відбувається поза тестовим часом.
Future<void> _settleImages(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

FilledButton _saveButton(WidgetTester tester) => tester.widget<FilledButton>(
  find.ancestor(
    of: find.text(AppStrings.save),
    matching: find.byWidgetPredicate((widget) => widget is FilledButton),
  ),
);

Future<void> _openProfile(WidgetTester tester) async {
  await tester.tap(find.text(MockData.demoUser.name));
  await tester.pumpAndSettle();
  expect(find.byType(ProfileScreen), findsOneWidget);
}

void main() {
  testWidgets('shows profile data and statistics', (tester) async {
    await pumpApp(tester, user: MockData.demoUser);
    await _openProfile(tester);

    expect(find.text(AppStrings.profileData), findsOneWidget);
    expect(find.text('ПЗ-32'), findsOneWidget);
    expect(find.text('6 дисциплін'), findsOneWidget);
    expect(find.text('28 матеріалів'), findsOneWidget);
    expect(find.text('Змінено 14 вер. 2026'), findsOneWidget);
  });

  testWidgets('saving an empty name is rejected', (tester) async {
    await pumpApp(tester, user: MockData.demoUser);
    await _openProfile(tester);

    await tester.enterText(fieldWithLabel(AppStrings.nameLabel), '  ');
    await tester.tap(find.text(AppStrings.saveChanges));
    await tester.pump();

    expect(find.text(AppStrings.nameRequired), findsOneWidget);
  });

  testWidgets('saved name appears in the sidebar', (tester) async {
    final auth = await pumpApp(tester, user: MockData.demoUser);
    await _openProfile(tester);

    await tester.enterText(
      fieldWithLabel(AppStrings.nameLabel),
      'Владислав Г.',
    );
    await tester.tap(find.text(AppStrings.saveChanges));
    await tester.pumpAndSettle();

    expect(auth.currentUser?.name, 'Владислав Г.');
    expect(find.text(AppStrings.changesSaved), findsOneWidget);
  });

  testWidgets('custom photo link must use HTTPS', (tester) async {
    await pumpApp(tester, user: MockData.demoUser);
    await _openProfile(tester);

    await tester.tap(find.byTooltip(AppStrings.changePhoto));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.chooseImage));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.changePhotoTitle), findsOneWidget);

    await tester.enterText(
      fieldWithLabel(AppStrings.customPhotoUrl),
      'http://example.com/photo.png',
    );
    await tester.tap(find.byTooltip(AppStrings.previewPhoto));
    await tester.pump();

    expect(find.text(AppStrings.photoUrlNotHttps), findsOneWidget);
    expect(_saveButton(tester).onPressed, isNull);
  });

  testWidgets('preset photo is previewed and saved', (tester) async {
    final auth = await pumpApp(tester, user: MockData.demoUser);
    await _openProfile(tester);
    _openPhotoDialog(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel(AppStrings.presetPhotoLabel(3)));
    await _settleImages(tester);
    expect(find.text(AppStrings.photoLoaded), findsOneWidget);

    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(auth.currentUser?.photoUrl, AppAvatars.presets[2]);
    expect(find.text(AppStrings.changePhotoTitle), findsNothing);
  });

  testWidgets('photo from the computer is uploaded to storage', (tester) async {
    final storage = FakeFileStorage();
    final picker = FakeFilePicker();
    final auth = await pumpApp(
      tester,
      user: MockData.demoUser,
      storage: storage,
      filePicker: picker,
    );
    await _openProfile(tester);
    _openPhotoDialog(tester);
    await tester.pumpAndSettle();

    picker.next = [FakeFilePicker.file('Фото.png', sizeBytes: 6 * 1024 * 1024)];
    await tester.tap(find.text(AppStrings.choosePhotoFile));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.fileTooLarge('Фото.png', 5)), findsOneWidget);
    expect(storage.files, isEmpty);

    picker.next = [
      PickedFile(
        name: 'Фото.png',
        sizeBytes: _pixel.length,
        readBytes: () async => _pixel,
      ),
    ];
    await tester.tap(find.text(AppStrings.choosePhotoFile));
    await _settleImages(tester);
    expect(find.text(AppStrings.photoLoaded), findsOneWidget);
    expect(storage.files, isEmpty);

    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    const path = 'users/${MockData.demoUserId}/avatar.png';
    expect(storage.files, {path: 'image/png'});
    expect(storage.deleted, ['users/${MockData.demoUserId}/avatar.jpg']);
    expect(
      auth.currentUser?.photoUrl,
      startsWith('https://storage.test/$path?v='),
    );
    expect(find.text(AppStrings.changePhotoTitle), findsNothing);
  });

  testWidgets('broken custom link cannot be saved', (tester) async {
    await pumpApp(tester, user: MockData.demoUser);
    await _openProfile(tester);
    _openPhotoDialog(tester);
    await tester.pumpAndSettle();

    await tester.enterText(
      fieldWithLabel(AppStrings.customPhotoUrl),
      'https://example.com/broken.png',
    );
    await tester.tap(find.byTooltip(AppStrings.previewPhoto));
    await _settleImages(tester);

    expect(find.text(AppStrings.photoLoadFailed), findsOneWidget);
    expect(_saveButton(tester).onPressed, isNull);
  });

  testWidgets('removing the photo restores the initials avatar', (
    tester,
  ) async {
    final auth = await pumpApp(
      tester,
      user: MockData.demoUser.copyWith(
        photoUrl: () => AppAvatars.presets.first,
      ),
    );
    await _openProfile(tester);

    await tester.tap(find.byTooltip(AppStrings.changePhoto));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.removePhoto));
    await tester.pumpAndSettle();

    expect(auth.currentUser?.photoUrl, isNull);
    expect(find.text(AppStrings.photoRemoved), findsOneWidget);
  });

  testWidgets('password change checks the current password', (tester) async {
    await pumpApp(tester, user: MockData.demoUser);
    await _openProfile(tester);

    await tester.tap(find.text(AppStrings.change));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.changePasswordTitle), findsOneWidget);

    await tester.enterText(
      fieldWithLabel(AppStrings.currentPasswordLabel),
      'wrong-pass1',
    );
    await tester.enterText(
      fieldWithLabel(AppStrings.newPasswordLabel),
      'newpass123',
    );
    await tester.enterText(
      fieldWithLabel(AppStrings.confirmNewPasswordLabel),
      'newpass123',
    );
    await tester.tap(find.text(AppStrings.changePasswordAction));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.wrongCurrentPassword), findsOneWidget);

    await tester.enterText(
      fieldWithLabel(AppStrings.currentPasswordLabel),
      MockData.demoPassword,
    );
    await tester.tap(find.text(AppStrings.changePasswordAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.changePasswordTitle), findsNothing);
    expect(find.text(AppStrings.passwordChanged), findsOneWidget);
  });

  testWidgets('password change explains that a recent sign-in is needed', (
    tester,
  ) async {
    final auth = await pumpApp(tester, user: MockData.demoUser);
    await _openProfile(tester);
    await tester.tap(find.text(AppStrings.change));
    await tester.pumpAndSettle();

    await tester.enterText(
      fieldWithLabel(AppStrings.currentPasswordLabel),
      MockData.demoPassword,
    );
    await tester.enterText(
      fieldWithLabel(AppStrings.newPasswordLabel),
      'newpass123',
    );
    await tester.enterText(
      fieldWithLabel(AppStrings.confirmNewPasswordLabel),
      'newpass123',
    );
    auth.failNextWith = AuthError.requiresRecentLogin;
    await tester.tap(find.text(AppStrings.changePasswordAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.requiresRecentLogin), findsOneWidget);
    expect(find.text(AppStrings.changePasswordTitle), findsOneWidget);
  });

  testWidgets('sign-out asks for confirmation and opens sign-in', (
    tester,
  ) async {
    final auth = await pumpApp(tester, user: MockData.demoUser);
    await _openProfile(tester);

    await tester.ensureVisible(find.text(AppStrings.signOut));
    await tester.tap(find.text(AppStrings.signOut));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.signOutTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.signOutConfirm));
    await tester.pumpAndSettle();

    expect(auth.currentUser, isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  group('Sign-in methods', () {
    testWidgets('Google is linked to the e-mail account', (tester) async {
      final auth = await pumpApp(tester, user: MockData.demoUser);
      await _openProfile(tester);

      await tester.ensureVisible(find.text(AppStrings.linkAccount));
      await tester.tap(find.text(AppStrings.linkAccount));
      await tester.pumpAndSettle();

      expect(auth.currentUser?.hasGoogle, isTrue);
      expect(auth.currentUser?.hasPassword, isTrue);
      expect(find.text(AppStrings.linked), findsOneWidget);
      expect(find.text(AppStrings.googleLinked), findsOneWidget);
    });

    testWidgets('Google account used by someone else is reported', (
      tester,
    ) async {
      final auth = await pumpApp(tester, user: MockData.demoUser);
      await _openProfile(tester);

      auth.failNextWith = AuthError.credentialAlreadyInUse;
      await tester.ensureVisible(find.text(AppStrings.linkAccount));
      await tester.tap(find.text(AppStrings.linkAccount));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.credentialAlreadyInUse), findsOneWidget);
      expect(auth.currentUser?.hasGoogle, isFalse);
    });

    testWidgets('Google-only account can set a password', (tester) async {
      final auth = await pumpApp(tester);
      await tester.tap(find.text(AppStrings.signInWithGoogle));
      await tester.pumpAndSettle();
      await _openProfile(tester);

      await tester.ensureVisible(find.text(AppStrings.setPassword));
      await tester.tap(find.text(AppStrings.setPassword));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.setPasswordTitle), findsOneWidget);
      expect(fieldWithLabel(AppStrings.currentPasswordLabel), findsNothing);

      await tester.enterText(
        fieldWithLabel(AppStrings.newPasswordLabel),
        'newpass123',
      );
      await tester.enterText(
        fieldWithLabel(AppStrings.confirmNewPasswordLabel),
        'newpass123',
      );
      await tester.tap(find.text(AppStrings.setPasswordAction));
      await tester.pumpAndSettle();

      expect(auth.currentUser?.hasPassword, isTrue);
      expect(find.text(AppStrings.passwordSet), findsOneWidget);
    });
  });
}
