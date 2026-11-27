import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/repositories/firebase_auth_repository.dart';
import 'data/services/analytics_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Перший екран залежить від збереженої сесії (FR-02), тому чекаємо,
  // доки Firebase Auth її прочитає.
  final auth = FirebaseAuthRepository();
  await auth.restoreSession();

  // Події аналітики прив'язуються до uid поточного користувача.
  final analytics = FirebaseAnalyticsService();
  void syncUserId() => analytics.setUserId(auth.currentUser?.id);
  auth.addListener(syncUserId);
  syncUserId();

  runApp(
    StudyMaterialsApp(
      auth: auth,
      // Дані каталогу — заглушка до інтеграції з Cloud Firestore.
      catalog: MockCatalogRepository(demoForAllUsers: true),
      analytics: analytics,
    ),
  );
}
