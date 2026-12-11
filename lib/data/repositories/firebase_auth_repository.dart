import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/profile_details.dart';
import '../models/user_profile.dart';
import '../services/error_reporter.dart';
import 'auth_repository.dart';
import 'profile_repository.dart';

/// Реалізація [AuthRepository] через Firebase Authentication.
///
/// Ім'я, пошту й фото зберігає Firebase Auth і дублює документ профілю
/// `users/{uid}` у Firestore ([ProfileRepository]), де також лежать
/// навчальний заклад, група й дата зміни пароля. Сесія зберігається
/// в Keychain і відновлюється під час запуску ([restoreSession]).
/// Вхід через Google виконує пакет google_sign_in, а Firebase отримує
/// його ID-токен як [AuthCredential]. Неочікувані помилки, які екран
/// показує як «Не вдалося виконати дію», надсилаються в [ErrorReporter].
class FirebaseAuthRepository extends AuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? auth,
    GoogleSignIn? google,
    ProfileRepository? profiles,
    this._errors,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _google = google ?? GoogleSignIn.instance,
       _profiles = profiles ?? FirestoreProfileRepository(errors: _errors);

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  final ProfileRepository _profiles;
  final ErrorReporter? _errors;
  Future<void>? _googleInitialization;
  StreamSubscription<User?>? _subscription;
  UserProfile? _currentUser;

  @override
  UserProfile? get currentUser => _currentUser;

  /// Чекає, доки Firebase прочитає збережену сесію, і підписується
  /// на зміни користувача (вхід, вихід, оновлення профілю).
  Future<void> restoreSession() async {
    await _auth.setLanguageCode('uk');
    await _publish(await _auth.authStateChanges().first);
    _subscription = _auth.userChanges().listen(_publish);
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await _run(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;
      await user.updateDisplayName(name);
      await _profiles.savePasswordChangedAt(user.uid, DateTime.now());
    });
    await _publish(_auth.currentUser);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _run(
      () => _auth.signInWithEmailAndPassword(email: email, password: password),
    );
    await _publish(_auth.currentUser);
  }

  @override
  Future<void> signInWithGoogle() async {
    final credential = await _googleCredential();
    await _run(() => _auth.signInWithCredential(credential));
    await _publish(_auth.currentUser);
  }

  @override
  Future<void> linkGoogle() async {
    final user = _requireUser();
    final credential = await _googleCredential();
    await _run(() => user.linkWithCredential(credential));
    await _publish(_auth.currentUser);
  }

  @override
  Future<void> linkPassword(String password) async {
    final user = _requireUser();
    await _run(
      () => user.linkWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: password),
      ),
    );
    await _profiles.savePasswordChangedAt(user.uid, DateTime.now());
    await _publish(_auth.currentUser);
  }

  /// Показує вікно входу Google і повертає облікові дані для Firebase.
  Future<AuthCredential> _googleCredential() async {
    try {
      await (_googleInitialization ??= _google.initialize(
        clientId: _auth.app.options.iosClientId,
      ));
      final account = await _google.authenticate();
      return GoogleAuthProvider.credential(
        idToken: account.authentication.idToken,
      );
    } on GoogleSignInException catch (e, stack) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthException(AuthError.cancelled);
      }
      await _report(e, stack, 'Google Sign-In: ${e.code.name}');
      throw const AuthException(AuthError.unknown);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _run(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _requireUser();
    // Повторна автентифікація перевіряє поточний пароль і запобігає
    // помилці requires-recent-login під час updatePassword().
    await _run(
      () => user.reauthenticateWithCredential(
        EmailAuthProvider.credential(
          email: user.email!,
          password: currentPassword,
        ),
      ),
      invalidCredentials: AuthError.wrongPassword,
    );
    await _run(() => user.updatePassword(newPassword));
    await _profiles.savePasswordChangedAt(user.uid, DateTime.now());
    await _publish(_auth.currentUser);
  }

  @override
  Future<void> updateProfile({
    required String name,
    required String institution,
    required String group,
  }) async {
    final user = _requireUser();
    if (name != user.displayName) {
      await _run(() => user.updateDisplayName(name));
    }
    await _profiles.saveStudyInfo(
      user.uid,
      institution: institution,
      group: group,
    );
    await _publish(_auth.currentUser);
  }

  @override
  Future<void> updatePhotoUrl(String? url) async {
    final user = _requireUser();
    if (url != null) {
      await _run(() => user.updatePhotoURL(url));
    } else {
      // Firebase Apple SDK не надсилає порожній photoURL, тому
      // updatePhotoURL(null) на macOS фото не видаляє. Видаляємо атрибут
      // через REST API Firebase Auth і перечитуємо користувача.
      await _deletePhotoUrl(user);
      await _run(user.reload);
    }
    await _publish(_auth.currentUser);
  }

  Future<void> _deletePhotoUrl(User user) async {
    final idToken = await _run(user.getIdToken);
    final endpoint = Uri.https(
      'identitytoolkit.googleapis.com',
      '/v1/accounts:update',
      {'key': _auth.app.options.apiKey},
    );
    final client = HttpClient();
    try {
      final request = await client.postUrl(endpoint);
      request.headers.contentType = ContentType.json;
      request.write(
        jsonEncode({
          'idToken': idToken,
          'deleteAttribute': ['PHOTO_URL'],
        }),
      );
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode != HttpStatus.ok) {
        // Тіло відповіді містить лише код помилки сервера, без токена.
        await _report(
          HttpException('accounts:update ${response.statusCode}: $body'),
          StackTrace.current,
          'Видалення фото профілю',
        );
        throw const AuthException(AuthError.unknown);
      }
    } on IOException {
      throw const AuthException(AuthError.network);
    } finally {
      client.close();
    }
  }

  @override
  Future<void> signOut() async {
    await _run(_auth.signOut);
    // Наступного разу Google знову запропонує обрати обліковий запис.
    if (_googleInitialization != null) await _google.signOut();
    await _publish(null);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  /// Перетворює користувача Firebase на [UserProfile] і сповіщає екрани.
  Future<void> _publish(User? user) async {
    if (user == null) {
      _currentUser = null;
    } else {
      final details = await _syncProfile(user);
      _currentUser = UserProfile(
        id: user.uid,
        name: user.displayName ?? '',
        email: user.email ?? '',
        photoUrl: user.photoURL,
        institution: details?.institution ?? '',
        group: details?.group ?? '',
        passwordChangedAt:
            details?.passwordChangedAt ?? user.metadata.creationTime,
        signInMethods: {
          for (final info in user.providerData)
            ?switch (info.providerId) {
              'password' => SignInMethod.password,
              'google.com' => SignInMethod.google,
              _ => null,
            },
        },
      );
    }
    notifyListeners();
  }

  /// Читає документ профілю і, якщо його ще немає (реєстрація, перший
  /// вхід через Google) або дані облікового запису змінилися, записує їх.
  Future<ProfileDetails?> _syncProfile(User user) async {
    final details = await _profiles.fetch(user.uid);
    final name = user.displayName ?? '';
    final email = user.email ?? '';
    if (details == null ||
        details.name != name ||
        details.email != email ||
        details.avatarUrl != user.photoURL) {
      await _profiles.saveAccount(
        user.uid,
        name: name,
        email: email,
        avatarUrl: user.photoURL,
        createdAt: details?.createdAt == null
            ? user.metadata.creationTime
            : null,
      );
    }
    return details;
  }

  User _requireUser() =>
      _auth.currentUser ?? (throw StateError('No signed-in user'));

  /// Нефатальна помилка: застосунок показав повідомлення і працює далі.
  Future<void> _report(Object error, StackTrace stack, String reason) async {
    debugPrint('$reason: $error');
    await _errors?.recordError(error, stack, reason: reason);
  }

  /// Виконує запит до Firebase і замінює [FirebaseAuthException] на
  /// [AuthException]. [invalidCredentials] уточнює значення помилки
  /// «неправильні облікові дані» для конкретної операції.
  Future<T> _run<T>(
    Future<T> Function() request, {
    AuthError invalidCredentials = AuthError.invalidCredentials,
  }) async {
    try {
      return await request();
    } on FirebaseAuthException catch (e, stack) {
      final error = authErrorFromCode(e.code);
      if (error == AuthError.unknown) {
        await _report(e, stack, 'FirebaseAuthException: ${e.code}');
      }
      throw AuthException(
        error == AuthError.invalidCredentials ? invalidCredentials : error,
      );
    }
  }
}

/// Відповідність кодів [FirebaseAuthException] причинам [AuthError].
@visibleForTesting
AuthError authErrorFromCode(String code) => switch (code) {
  // Із захистом від перебору email Firebase не розрізняє
  // «немає користувача» і «неправильний пароль».
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' ||
  'invalid-email' => AuthError.invalidCredentials,
  'email-already-in-use' => AuthError.emailAlreadyInUse,
  'weak-password' ||
  'password-does-not-meet-requirements' => AuthError.weakPassword,
  'requires-recent-login' => AuthError.requiresRecentLogin,
  'too-many-requests' => AuthError.tooManyRequests,
  'network-request-failed' => AuthError.network,
  'user-disabled' => AuthError.userDisabled,
  'account-exists-with-different-credential' =>
    AuthError.accountExistsWithDifferentCredential,
  'credential-already-in-use' => AuthError.credentialAlreadyInUse,
  'provider-already-linked' => AuthError.providerAlreadyLinked,
  _ => AuthError.unknown,
};
