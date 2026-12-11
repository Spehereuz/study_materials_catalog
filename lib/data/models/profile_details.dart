import 'package:flutter/foundation.dart';

import 'firestore_dates.dart';

/// Документ профілю `users/{userId}` у Cloud Firestore (модель ЛР2).
/// Ім'я, пошта й фото дублюють дані Firebase Auth, а навчальний заклад,
/// група й дата зміни пароля зберігаються лише тут.
@immutable
class ProfileDetails {
  const ProfileDetails({
    this.name = '',
    this.email = '',
    this.institution = '',
    this.group = '',
    this.avatarUrl,
    this.createdAt,
    this.passwordChangedAt,
  });

  factory ProfileDetails.fromMap(Map<String, dynamic> map) {
    return ProfileDetails(
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      institution: map['institution'] as String? ?? '',
      group: map['group'] as String? ?? '',
      avatarUrl: map['avatarUrl'] as String?,
      createdAt: FirestoreDates.readOptional(map['createdAt']),
      passwordChangedAt: FirestoreDates.readOptional(map['passwordChangedAt']),
    );
  }

  final String name;
  final String email;
  final String institution;
  final String group;

  /// Посилання на фото профілю або `null` для аватара з ініціалами.
  final String? avatarUrl;
  final DateTime? createdAt;
  final DateTime? passwordChangedAt;
}
