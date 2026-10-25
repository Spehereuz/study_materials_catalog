import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/services/catalog_repository.dart';
import 'data/services/mock_auth_service.dart';
import 'data/services/photo_picker.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    StudyMaterialsApp(
      auth: MockAuthService(),
      catalog: MockCatalogRepository(),
      photoPicker: const MockPhotoPicker(),
    ),
  );
}
