import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_viva/features/settings/domain/app_settings.dart';
import 'package:ruta_viva/features/settings/presentation/settings_controller.dart';

import '../../../helpers/fake_settings_repository.dart';

void main() {
  late FakeSettingsRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeSettingsRepository();
    container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  test('defaults follow the system theme and language', () {
    expect(container.read(themeModeProvider), ThemeMode.system);
    expect(container.read(localeProvider), isNull);
  });

  test('setLanguageCode updates the locale and persists it', () async {
    await container
        .read(settingsControllerProvider.notifier)
        .setLanguageCode('es');

    expect(container.read(localeProvider), const Locale('es'));
    expect(repository.stored.languageCode, 'es');
  });

  test('setLanguageCode(null) returns to the system language', () async {
    final notifier = container.read(settingsControllerProvider.notifier);
    await notifier.setLanguageCode('en');
    await notifier.setLanguageCode(null);

    expect(container.read(localeProvider), isNull);
    expect(repository.stored.languageCode, isNull);
  });

  test('setThemePreference maps to ThemeMode and persists it', () async {
    await container
        .read(settingsControllerProvider.notifier)
        .setThemePreference(ThemePreference.dark);

    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(repository.stored.themePreference, ThemePreference.dark);
  });

  test('loads previously stored settings on start', () {
    final stored = FakeSettingsRepository(
      const AppSettings(
        themePreference: ThemePreference.light,
        languageCode: 'es',
      ),
    );
    final restored = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(stored)],
    );
    addTearDown(restored.dispose);

    expect(restored.read(themeModeProvider), ThemeMode.light);
    expect(restored.read(localeProvider), const Locale('es'));
  });
}
