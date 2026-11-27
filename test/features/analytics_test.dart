import 'package:flutter_test/flutter_test.dart';

import 'package:study_materials_catalog/core/constants/app_strings.dart';
import 'package:study_materials_catalog/data/mock/mock_data.dart';

import '../helpers/fake_analytics.dart';
import '../helpers/pump_app.dart';

void main() {
  testWidgets('sign-in logs the screen views and the login event', (
    tester,
  ) async {
    final analytics = FakeAnalytics();
    await pumpApp(tester, analytics: analytics);

    await tester.enterText(
      fieldWithLabel(AppStrings.emailLabel),
      MockData.demoEmail,
    );
    await tester.enterText(
      fieldWithLabel(AppStrings.passwordLabel),
      MockData.demoPassword,
    );
    await tester.tap(find.text(AppStrings.signIn));
    await tester.pumpAndSettle();

    expect(analytics.events, ['screen:login', 'login:password', 'screen:home']);
  });

  testWidgets('switching sections logs each screen once', (tester) async {
    final analytics = FakeAnalytics();
    await pumpApp(tester, user: MockData.demoUser, analytics: analytics);

    // Повторний вибір того самого розділу не є новим переглядом.
    final searchItem = find.text(AppStrings.navSearch).first;
    await tester.tap(searchItem);
    await tester.pumpAndSettle();
    await tester.tap(searchItem);
    await tester.pumpAndSettle();

    expect(analytics.events, ['screen:home', 'screen:search']);
  });

  testWidgets('Google sign-in logs the login method', (tester) async {
    final analytics = FakeAnalytics();
    await pumpApp(tester, analytics: analytics);

    await tester.tap(find.text(AppStrings.signInWithGoogle));
    await tester.pumpAndSettle();

    expect(analytics.events, contains('login:google'));
  });

  testWidgets('registration logs the sign_up event', (tester) async {
    final analytics = FakeAnalytics();
    await pumpApp(tester, analytics: analytics);

    await tester.tap(find.text(AppStrings.createAccount));
    await tester.pumpAndSettle();
    await tester.enterText(fieldWithLabel(AppStrings.nameLabel), 'Олена');
    await tester.enterText(
      fieldWithLabel(AppStrings.emailLabel),
      'olena@example.com',
    );
    await tester.enterText(
      fieldWithLabel(AppStrings.passwordLabel),
      'secret123',
    );
    await tester.enterText(
      fieldWithLabel(AppStrings.confirmPasswordLabel),
      'secret123',
    );
    await tester.tap(find.text(AppStrings.register));
    await tester.pumpAndSettle();

    expect(
      analytics.events,
      containsAllInOrder(['screen:register', 'sign_up:password']),
    );
  });
}
