/// How the app chooses between light and dark.
enum ThemePreference { system, light, dark }

/// User preferences stored on the device.
///
/// [languageCode] is `null` when the app follows the device language.
class AppSettings {
  const AppSettings({
    this.themePreference = ThemePreference.system,
    this.languageCode,
  });

  final ThemePreference themePreference;
  final String? languageCode;

  AppSettings withThemePreference(ThemePreference value) =>
      AppSettings(themePreference: value, languageCode: languageCode);

  AppSettings withLanguageCode(String? value) =>
      AppSettings(themePreference: themePreference, languageCode: value);

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themePreference == themePreference &&
      other.languageCode == languageCode;

  @override
  int get hashCode => Object.hash(themePreference, languageCode);
}
