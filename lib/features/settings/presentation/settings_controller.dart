import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

/// Provides the [SettingsRepository]. Overridden in `main.dart` with the
/// shared_preferences implementation, and in tests with a fake.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError('Override settingsRepositoryProvider'),
);

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// Holds the current [AppSettings] and persists every change.
class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> setThemePreference(ThemePreference value) async {
    state = state.withThemePreference(value);
    await ref.read(settingsRepositoryProvider).saveThemePreference(value);
  }

  Future<void> setLanguageCode(String? value) async {
    state = state.withLanguageCode(value);
    await ref.read(settingsRepositoryProvider).saveLanguageCode(value);
  }
}

/// Maps the stored preference to Flutter's [ThemeMode].
final themeModeProvider = Provider<ThemeMode>((ref) {
  final preference = ref.watch(
    settingsControllerProvider.select((s) => s.themePreference),
  );
  return switch (preference) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };
});

/// The locale chosen by the user, or `null` to follow the device.
final localeProvider = Provider<Locale?>((ref) {
  final code = ref.watch(
    settingsControllerProvider.select((s) => s.languageCode),
  );
  return code == null ? null : Locale(code);
});
