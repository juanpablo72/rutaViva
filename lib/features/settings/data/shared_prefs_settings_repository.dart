import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

/// [SettingsRepository] backed by `shared_preferences`.
///
/// Uses [SharedPreferencesWithCache] so reads are synchronous after the
/// cache is created once at startup.
class SharedPrefsSettingsRepository implements SettingsRepository {
  SharedPrefsSettingsRepository(this._prefs);

  static const _themeKey = 'settings.theme';
  static const _languageKey = 'settings.language';

  /// Keys this repository may read; pass to [SharedPreferencesWithCacheOptions].
  static const keys = {_themeKey, _languageKey};

  final SharedPreferencesWithCache _prefs;

  @override
  AppSettings load() {
    final themeName = _prefs.getString(_themeKey);
    final theme = ThemePreference.values.firstWhere(
      (value) => value.name == themeName,
      orElse: () => ThemePreference.system,
    );
    return AppSettings(
      themePreference: theme,
      languageCode: _prefs.getString(_languageKey),
    );
  }

  @override
  Future<void> saveThemePreference(ThemePreference value) =>
      _prefs.setString(_themeKey, value.name);

  @override
  Future<void> saveLanguageCode(String? value) => value == null
      ? _prefs.remove(_languageKey)
      : _prefs.setString(_languageKey, value);
}
