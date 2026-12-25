import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_viva/app.dart';
import 'package:ruta_viva/features/auth/presentation/auth_providers.dart';
import 'package:ruta_viva/features/settings/domain/app_settings.dart';
import 'package:ruta_viva/features/settings/presentation/settings_controller.dart';

import 'fake_auth_repository.dart';
import 'fake_settings_repository.dart';

/// Pumps the whole app with in-memory repositories and waits for the auth
/// gate to choose the first screen.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  FakeSettingsRepository? settings,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          settings ??
              FakeSettingsRepository(const AppSettings(languageCode: 'en')),
        ),
        authRepositoryProvider.overrideWithValue(auth),
      ],
      child: const RutaVivaApp(),
    ),
  );
  await tester.pumpAndSettle();
}
