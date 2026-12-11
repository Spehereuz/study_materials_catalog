import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/profile_details.dart';
import '../services/error_reporter.dart';

/// Профіль користувача в документі `users/{userId}`. Кожен метод
/// оновлює лише свої поля, тож одночасні записи не затирають одне одного.
abstract interface class ProfileRepository {
  /// Документ профілю або `null`, якщо його ще немає.
  Future<ProfileDetails?> fetch(String userId);

  /// Створює документ або оновлює дані облікового запису Firebase Auth
  /// (FR-01, FR-05, FR-06). [createdAt] записується лише якщо задано.
  Future<void> saveAccount(
    String userId, {
    required String name,
    required String email,
    required String? avatarUrl,
    DateTime? createdAt,
  });

  /// Навчальний заклад і група (FR-05).
  Future<void> saveStudyInfo(
    String userId, {
    required String institution,
    required String group,
  });

  /// Дата останньої зміни пароля (FR-07).
  Future<void> savePasswordChangedAt(String userId, DateTime at);
}

/// Реалізація через Cloud Firestore.
///
/// Без мережі Firestore підтверджує запис лише після відновлення
/// зв'язку, але одразу зберігає його в локальному кеші, і наступне
/// читання вже бачить зміну. Тому методи запису не чекають сервера,
/// а помилку надсилають в [ErrorReporter].
class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository({FirebaseFirestore? firestore, this._errors})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  final ErrorReporter? _errors;

  DocumentReference<Map<String, dynamic>> _doc(String userId) =>
      _db.collection('users').doc(userId);

  @override
  Future<ProfileDetails?> fetch(String userId) async {
    try {
      final snapshot = await _doc(userId).get();
      final data = snapshot.data();
      return data == null ? null : ProfileDetails.fromMap(data);
    } on FirebaseException catch (error, stack) {
      // Офлайн і без кешу документа: профіль покажемо без цих даних.
      await _errors?.recordError(error, stack, reason: 'Profile: fetch');
      return null;
    }
  }

  @override
  Future<void> saveAccount(
    String userId, {
    required String name,
    required String email,
    required String? avatarUrl,
    DateTime? createdAt,
  }) => _merge(userId, {
    'name': name,
    'email': email,
    'avatarUrl': avatarUrl,
    if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt),
  });

  @override
  Future<void> saveStudyInfo(
    String userId, {
    required String institution,
    required String group,
  }) => _merge(userId, {'institution': institution, 'group': group});

  @override
  Future<void> savePasswordChangedAt(String userId, DateTime at) =>
      _merge(userId, {'passwordChangedAt': Timestamp.fromDate(at)});

  Future<void> _merge(String userId, Map<String, dynamic> fields) {
    unawaited(
      _doc(userId)
          .set(fields, SetOptions(merge: true))
          .catchError(
            (Object error, StackTrace stack) => _errors?.recordError(
              error,
              stack,
              reason: 'Profile: save ${fields.keys.join(', ')}',
            ),
          ),
    );
    return Future.value();
  }
}
