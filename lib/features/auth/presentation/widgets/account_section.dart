import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/failure_banner.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/app_user.dart';
import '../auth_action_controller.dart';
import '../auth_providers.dart';
import '../delete_account_dialog.dart';

/// Account card on the settings screen: identity, sign out, delete account.
class AccountSection extends ConsumerWidget {
  const AccountSection({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.accountSignOutTitle),
        content: Text(l10n.accountSignOutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.accountSignOut),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref
        .read(authActionProvider.notifier)
        .run(AuthAction.signOut, (repository) => repository.signOut());
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
  ) async {
    ref.read(authActionProvider.notifier).clearFailure();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => DeleteAccountDialog(user: user),
    );
    // The dialog shares this controller; do not repeat its error here.
    if (context.mounted) ref.read(authActionProvider.notifier).clearFailure();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final user = ref.watch(currentUserProvider).value;
    final action = ref.watch(authActionProvider);
    if (user == null) return const SizedBox.shrink();

    final name = user.displayName?.trim() ?? '';
    return Column(
      children: [
        FailureBanner(failure: action.running == null ? action.failure : null),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.account_circle_outlined),
                title: Text(name.isEmpty ? user.email : name),
                subtitle: name.isEmpty ? null : Text(user.email),
              ),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: Text(l10n.accountSignOut),
                enabled: !action.isBusy,
                onTap: () => _signOut(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded),
                title: Text(l10n.accountDelete),
                iconColor: scheme.error,
                textColor: scheme.error,
                enabled: !action.isBusy,
                onTap: () => _delete(context, ref, user),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
