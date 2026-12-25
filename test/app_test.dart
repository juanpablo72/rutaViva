import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_viva/features/auth/presentation/login_screen.dart';
import 'package:ruta_viva/features/settings/domain/app_settings.dart';

import 'helpers/fake_auth_repository.dart';
import 'helpers/fake_settings_repository.dart';
import 'helpers/pump_app.dart';

void main() {
  testWidgets('without a session the app opens on login', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository());
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('with a stored session the app opens on home', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository(user: testUser));
    expect(find.text('My trips'), findsOneWidget);
    expect(find.text('No trips yet'), findsOneWidget);
  });

  testWidgets('switching to Spanish translates the UI and is saved', (
    tester,
  ) async {
    final settings = FakeSettingsRepository(
      const AppSettings(languageCode: 'en'),
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(user: testUser),
      settings: settings,
    );

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();

    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.text('Idioma'), findsOneWidget);
    expect(settings.stored.languageCode, 'es');

    // Back on home, the screen is in Spanish too.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Mis viajes'), findsOneWidget);
  });

  testWidgets('dark preference renders the dark theme', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(),
      settings: FakeSettingsRepository(
        const AppSettings(
          themePreference: ThemePreference.dark,
          languageCode: 'en',
        ),
      ),
    );

    final context = tester.element(find.byType(LoginScreen));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
