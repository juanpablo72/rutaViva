import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/failure_banner.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/app_user.dart';
import '../domain/auth_validators.dart';
import 'auth_action_controller.dart';
import 'widgets/auth_text_field.dart';

/// Confirms account deletion and re-authenticates in the same step. On
/// success the router leaves for the login screen, closing this dialog.
class DeleteAccountDialog extends ConsumerStatefulWidget {
  const DeleteAccountDialog({super.key, required this.user});

  final AppUser user;

  @override
  ConsumerState<DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<DeleteAccountDialog> {
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(authActionProvider.notifier)
        .run(
          AuthAction.deleteAccount,
          (repository) => repository.deleteAccount(
            password: widget.user.hasPassword ? _password.text : null,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final action = ref.watch(authActionProvider);
    final hasPassword = widget.user.hasPassword;

    return PopScope(
      canPop: !action.isBusy,
      child: AlertDialog(
        scrollable: true,
        icon: Icon(Icons.warning_amber_rounded, color: scheme.error),
        title: Text(l10n.accountDeleteTitle, textAlign: TextAlign.center),
        content: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.accountDeleteBody),
              const SizedBox(height: AppSpacing.md),
              Text(
                hasPassword
                    ? l10n.accountDeletePasswordHint
                    : l10n.accountDeleteGoogleHint,
              ),
              const SizedBox(height: AppSpacing.md),
              FailureBanner(failure: action.failure),
              if (hasPassword)
                AuthTextField(
                  controller: _password,
                  label: l10n.authPasswordLabel,
                  icon: Icons.lock_outline_rounded,
                  validate: AuthValidators.existingPassword,
                  obscure: true,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  enabled: !action.isBusy,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: action.isBusy ? null : () => Navigator.pop(context),
            child: Text(l10n.commonCancel),
          ),
          LoadingButton(
            label: l10n.accountDelete,
            loading: action.isBusy,
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
