import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_viva/app.dart';
import 'package:ruta_viva/features/auth/presentation/splash_screen.dart';
import 'package:ruta_viva/features/settings/domain/app_settings.dart';
import 'package:ruta_viva/features/settings/presentation/settings_controller.dart';

import 'helpers/fake_settings_repository.dart';

void main() {
  Future<FakeSettingsRepository> pumpApp(
    WidgetTester tester, {
    AppSettings settings = const AppSettings(languageCode: 'en'),
  }) async {
    final repository = FakeSettingsRepository(settings);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
        child: const RutaVivaApp(),
      ),
    );
    // Let the splash finish and navigate to login.
    await tester.pump(SplashScreen.displayDuration);
    await tester.pumpAndSettle();
    return repository;
  }

  testWidgets('splash → login → home flow', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Explore the app'));
    await tester.pumpAndSettle();

    expect(find.text('My trips'), findsOneWidget);
    expect(find.text('No trips yet'), findsOneWidget);
  });

  testWidgets('switching to Spanish translates the UI and is saved', (
    tester,
  ) async {
    final repository = await pumpApp(tester);
    await tester.tap(find.text('Explore the app'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();

    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.text('Idioma'), findsOneWidget);
    expect(repository.stored.languageCode, 'es');

    // Back on home, the screen is in Spanish too.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Mis viajes'), findsOneWidget);
  });

  testWidgets('dark preference renders the dark theme', (tester) async {
    await pumpApp(
      tester,
      settings: const AppSettings(
        themePreference: ThemePreference.dark,
        languageCode: 'en',
      ),
    );

    final context = tester.element(find.text('Explore the app'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
