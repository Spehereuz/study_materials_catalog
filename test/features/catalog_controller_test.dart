import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/data/mock/mock_data.dart';
import 'package:study_materials_catalog/data/repositories/catalog_repository.dart';
import 'package:study_materials_catalog/features/shell/catalog_controller.dart';

void main() {
  test('catalog follows the signed-in user', () async {
    final controller = CatalogController(
      MockCatalogRepository(latency: Duration.zero),
    );

    controller.syncUser(MockData.demoUser);
    await pumpEventQueue();
    expect(controller.snapshot.disciplines, isNotEmpty);

    controller.syncUser(null);
    expect(controller.snapshot.isEmpty, isTrue);
  });
}
