import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/repositories/mock_auth_repository.dart';
import 'data/services/photo_picker.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    StudyMaterialsApp(
      auth: MockAuthRepository(),
      catalog: MockCatalogRepository(),
      photoPicker: const MockPhotoPicker(),
    ),
  );
}
