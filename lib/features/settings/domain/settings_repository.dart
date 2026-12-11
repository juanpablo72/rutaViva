import 'app_settings.dart';

/// Reads and persists [AppSettings] on the device.
abstract interface class SettingsRepository {
  /// Returns the stored settings, or defaults when nothing is stored.
  AppSettings load();

  Future<void> saveThemePreference(ThemePreference value);

  /// Pass `null` to follow the device language.
  Future<void> saveLanguageCode(String? value);
}
