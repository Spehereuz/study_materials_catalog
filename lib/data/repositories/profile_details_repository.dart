import 'package:flutter/foundation.dart';

/// Дані профілю, яких немає у Firebase Auth: навчальний заклад, група
/// і дата зміни пароля. За ЛР2 вони зберігатимуться в документі
/// `users/{userId}` у Cloud Firestore.
@immutable
class ProfileDetails {
  const ProfileDetails({
    this.institution = '',
    this.group = '',
    this.passwordChangedAt,
  });

  final String institution;
  final String group;
  final DateTime? passwordChangedAt;

  ProfileDetails copyWith({
    String? institution,
    String? group,
    DateTime? passwordChangedAt,
  }) {
    return ProfileDetails(
      institution: institution ?? this.institution,
      group: group ?? this.group,
      passwordChangedAt: passwordChangedAt ?? this.passwordChangedAt,
    );
  }
}

abstract interface class ProfileDetailsRepository {
  Future<ProfileDetails> fetch(String userId);

  Future<void> save(String userId, ProfileDetails details);
}

/// Заглушка до інтеграції з Cloud Firestore: дані живуть у пам'яті
/// до перезапуску застосунку.
class InMemoryProfileDetailsRepository implements ProfileDetailsRepository {
  final _details = <String, ProfileDetails>{};

  @override
  Future<ProfileDetails> fetch(String userId) async =>
      _details[userId] ?? const ProfileDetails();

  @override
  Future<void> save(String userId, ProfileDetails details) async {
    _details[userId] = details;
  }
}
