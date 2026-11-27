import '../../core/constants/app_strings.dart';
import '../../data/repositories/auth_repository.dart';

/// Зрозумілий користувачу текст замість технічного опису помилки.
extension AuthErrorText on AuthError {
  String get message => switch (this) {
    AuthError.invalidCredentials => AppStrings.invalidCredentials,
    AuthError.emailAlreadyInUse => AppStrings.emailAlreadyInUse,
    AuthError.weakPassword => AppStrings.weakPassword,
    AuthError.wrongPassword => AppStrings.wrongCurrentPassword,
    AuthError.requiresRecentLogin => AppStrings.requiresRecentLogin,
    AuthError.tooManyRequests => AppStrings.tooManyRequests,
    AuthError.network => AppStrings.networkError,
    AuthError.userDisabled => AppStrings.userDisabled,
    AuthError.cancelled => AppStrings.googleSignInCancelled,
    AuthError.accountExistsWithDifferentCredential =>
      AppStrings.accountExistsWithDifferentCredential,
    AuthError.credentialAlreadyInUse => AppStrings.credentialAlreadyInUse,
    AuthError.providerAlreadyLinked => AppStrings.providerAlreadyLinked,
    AuthError.unknown => AppStrings.unknownAuthError,
  };
}
