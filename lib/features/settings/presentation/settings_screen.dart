import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/widgets/account_section.dart';
import '../domain/app_settings.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _SectionHeader(l10n.settingsThemeSection),
          SegmentedButton<ThemePreference>(
            segments: [
              ButtonSegment(
                value: ThemePreference.system,
                icon: const Icon(Icons.brightness_auto_outlined),
                label: Text(l10n.settingsThemeSystem),
              ),
              ButtonSegment(
                value: ThemePreference.light,
                icon: const Icon(Icons.light_mode_outlined),
                label: Text(l10n.settingsThemeLight),
              ),
              ButtonSegment(
                value: ThemePreference.dark,
                icon: const Icon(Icons.dark_mode_outlined),
                label: Text(l10n.settingsThemeDark),
              ),
            ],
            selected: {settings.themePreference},
            onSelectionChanged: (selection) =>
                controller.setThemePreference(selection.single),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(l10n.settingsLanguageSection),
          Card(
            child: Column(
              children: [
                _LanguageTile(
                  label: l10n.settingsLanguageSystem,
                  selected: settings.languageCode == null,
                  onTap: () => controller.setLanguageCode(null),
                ),
                // Each language shows its own name in its own language, so
                // adding an ARB file adds an entry here automatically.
                for (final locale in AppLocalizations.supportedLocales)
                  _LanguageTile(
                    label: lookupAppLocalizations(locale).languageName,
                    selected: settings.languageCode == locale.languageCode,
                    onTap: () =>
                        controller.setLanguageCode(locale.languageCode),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(l10n.accountSection),
          const AccountSection(),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        bottom: AppSpacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      selected: selected,
      trailing: selected ? const Icon(Icons.check_rounded) : null,
      onTap: onTap,
    );
  }
}
