import '../constants/app_strings.dart';

/// Валідатори полів форм. Повертають текст помилки або `null`,
/// якщо значення коректне.
abstract final class Validators {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final _letterPattern = RegExp(r'[A-Za-zА-Яа-яЄєІіЇїҐґ]');
  static final _digitPattern = RegExp(r'\d');

  static const minPasswordLength = 8;

  /// Електронна пошта: обов'язкова й у форматі name@example.com.
  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppStrings.emailRequired;
    if (!_emailPattern.hasMatch(text)) return AppStrings.emailInvalid;
    return null;
  }

  /// Пароль на екрані входу: лише перевірка, що поле заповнене.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return AppStrings.passwordRequired;
    return null;
  }

  /// Поточний пароль під час його зміни: поле має бути заповнене.
  static String? currentPassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.currentPasswordRequired;
    }
    return null;
  }

  /// Новий пароль: щонайменше 8 символів, літери та цифри (FR-01, FR-07).
  static String? newPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return AppStrings.passwordRequired;
    final isStrong =
        text.length >= minPasswordLength &&
        _letterPattern.hasMatch(text) &&
        _digitPattern.hasMatch(text);
    return isStrong ? null : AppStrings.passwordTooWeak;
  }

  /// Підтвердження пароля має збігатися з [original].
  static String? confirmPassword(String? value, String original) {
    final text = value ?? '';
    if (text.isEmpty) return AppStrings.confirmPasswordRequired;
    if (text != original) return AppStrings.passwordsDoNotMatch;
    return null;
  }

  /// Ім'я користувача не може бути порожнім (FR-05).
  /// Адреса посилання матеріалу: абсолютна, з http:// або https:// (FR-17).
  static String? url(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppStrings.urlRequired;
    final uri = Uri.tryParse(text);
    final isWeb =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    return isWeb ? null : AppStrings.urlInvalid;
  }

  static String? name(String? value) {
    if ((value?.trim() ?? '').isEmpty) return AppStrings.nameRequired;
    return null;
  }

  /// Посилання на фото профілю: абсолютна адреса з протоколом HTTPS (FR-06).
  static String? photoUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppStrings.photoUrlRequired;
    final uri = Uri.tryParse(text);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return AppStrings.photoUrlInvalid;
    }
    if (uri.scheme != 'https') return AppStrings.photoUrlNotHttps;
    return null;
  }
}
