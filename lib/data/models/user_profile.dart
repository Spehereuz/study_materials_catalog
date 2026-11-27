import 'package:flutter/foundation.dart';

/// Способи входу, пов'язані з обліковим записом.
enum SignInMethod { password, google }

/// Профіль користувача (див. «Об'єкти даних» у ЛР2).
@immutable
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.institution = '',
    this.group = '',
    this.photoUrl,
    this.passwordChangedAt,
    this.signInMethods = const {SignInMethod.password},
  });

  final String id;
  final String name;
  final String email;
  final String institution;
  final String group;

  /// HTTPS-посилання на фото або `null` для аватара з ініціалами.
  final String? photoUrl;

  /// `null`, якщо дата невідома (Firebase Auth її не зберігає).
  final DateTime? passwordChangedAt;
  final Set<SignInMethod> signInMethods;

  bool get hasPassword => signInMethods.contains(SignInMethod.password);
  bool get hasGoogle => signInMethods.contains(SignInMethod.google);

  /// Ім'я без прізвища — для привітання на головному екрані.
  String get firstName => _words.isEmpty ? '' : _words.first;

  /// Ініціали для аватара: «Владислав Гардецький» → «ВГ».
  String get initials {
    final letters = _words.take(2).map((word) => word.substring(0, 1));
    return letters.join().toUpperCase();
  }

  List<String> get _words =>
      name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  /// [photoUrl] передається як функція, щоб можна було скинути фото в `null`.
  UserProfile copyWith({
    String? name,
    String? institution,
    String? group,
    ValueGetter<String?>? photoUrl,
    DateTime? passwordChangedAt,
    Set<SignInMethod>? signInMethods,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email,
      institution: institution ?? this.institution,
      group: group ?? this.group,
      photoUrl: photoUrl == null ? this.photoUrl : photoUrl(),
      passwordChangedAt: passwordChangedAt ?? this.passwordChangedAt,
      signInMethods: signInMethods ?? this.signInMethods,
    );
  }
}
