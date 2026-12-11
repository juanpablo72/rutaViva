import 'package:ruta_viva/features/settings/domain/app_settings.dart';
import 'package:ruta_viva/features/settings/domain/settings_repository.dart';

/// In-memory [SettingsRepository] for tests.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.stored = const AppSettings()]);

  AppSettings stored;

  @override
  AppSettings load() => stored;

  @override
  Future<void> saveThemePreference(ThemePreference value) async {
    stored = stored.withThemePreference(value);
  }

  @override
  Future<void> saveLanguageCode(String? value) async {
    stored = stored.withLanguageCode(value);
  }
}
