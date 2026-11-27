import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/data/repositories/auth_repository.dart';
import 'package:study_materials_catalog/data/repositories/firebase_auth_repository.dart';

void main() {
  test('maps Firebase Auth error codes to AuthError', () {
    const expected = {
      'invalid-credential': AuthError.invalidCredentials,
      'wrong-password': AuthError.invalidCredentials,
      'user-not-found': AuthError.invalidCredentials,
      'invalid-email': AuthError.invalidCredentials,
      'email-already-in-use': AuthError.emailAlreadyInUse,
      'weak-password': AuthError.weakPassword,
      'password-does-not-meet-requirements': AuthError.weakPassword,
      'requires-recent-login': AuthError.requiresRecentLogin,
      'too-many-requests': AuthError.tooManyRequests,
      'network-request-failed': AuthError.network,
      'user-disabled': AuthError.userDisabled,
      'account-exists-with-different-credential':
          AuthError.accountExistsWithDifferentCredential,
      'credential-already-in-use': AuthError.credentialAlreadyInUse,
      'provider-already-linked': AuthError.providerAlreadyLinked,
      'keychain-error': AuthError.unknown,
    };
    expected.forEach((code, error) {
      expect(authErrorFromCode(code), error, reason: code);
    });
  });
}
