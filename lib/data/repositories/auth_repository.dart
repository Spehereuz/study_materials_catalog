import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';

/// Причини, з яких операція автентифікації може не вдатися.
enum AuthError {
  /// Неправильна пошта або пароль під час входу.
  invalidCredentials,
  emailAlreadyInUse,

  /// Пароль не відповідає політиці паролів Firebase.
  weakPassword,

  /// Неправильний поточний пароль під час зміни пароля.
  wrongPassword,

  /// Операція потребує повторного входу (requires-recent-login).
  requiresRecentLogin,
  tooManyRequests,
  network,
  userDisabled,

  /// Користувач закрив вікно входу Google — повідомлення не потрібне.
  cancelled,

  /// Пошта вже зареєстрована з іншим способом входу.
  accountExistsWithDifferentCredential,

  /// Цей обліковий запис Google пов'язаний з іншим користувачем.
  credentialAlreadyInUse,
  providerAlreadyLinked,
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.error);

  final AuthError error;

  @override
  String toString() => 'AuthException($error)';
}

/// Автентифікація та керування профілем користувача. Екрани звертаються
/// лише до цього контракту, тому реалізацію (Firebase Auth або заглушку
/// для тестів) підставляють у `main.dart`. Помилки передаються як
/// [AuthException].
abstract class AuthRepository extends ChangeNotifier {
  /// Користувач поточної сесії або `null`, якщо вхід не виконано.
  UserProfile? get currentUser;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signIn({required String email, required String password});

  /// Вхід через обліковий запис Google.
  Future<void> signInWithGoogle();

  /// Пов'язує Google з поточним обліковим записом (linkWithCredential),
  /// щоб входити будь-яким із способів в один профіль.
  Future<void> linkGoogle();

  /// Додає вхід за паролем до облікового запису, створеного через Google.
  Future<void> linkPassword(String password);

  Future<void> sendPasswordResetEmail(String email);

  /// Підтверджує поточний пароль і встановлює новий (FR-07).
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> updateProfile({
    required String name,
    required String institution,
    required String group,
  });

  /// Зберігає HTTPS-посилання на фото профілю; `null` видаляє фото (FR-06).
  Future<void> updatePhotoUrl(String? url);

  Future<void> signOut();
}
