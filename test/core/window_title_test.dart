import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/utils/window_title.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(WindowTitle.channel, null));

  test('the title is sent to the native window', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(WindowTitle.channel, (call) async {
      calls.add(call);
      return null;
    });

    await WindowTitle.set('Каталог матеріалів DEV');

    expect(calls.single.method, 'setTitle');
    expect(calls.single.arguments, 'Каталог матеріалів DEV');
  });

  test('a missing native handler is ignored', () async {
    await expectLater(WindowTitle.set('Каталог'), completes);
  });
}
