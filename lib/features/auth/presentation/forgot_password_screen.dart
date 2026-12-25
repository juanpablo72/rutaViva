import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/failure_banner.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_validators.dart';
import 'auth_action_controller.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  late final _email = TextEditingController(text: widget.initialEmail);
  final _formKey = GlobalKey<FormState>();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final languageCode = Localizations.localeOf(context).languageCode;
    final sent = await ref
        .read(authActionProvider.notifier)
        .run(
          AuthAction.resetPassword,
          (repository) => repository.sendPasswordReset(
            email: _email.text,
            languageCode: languageCode,
          ),
        );
    if (sent && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Watched in both states: the controller is disposed without listeners.
    final action = ref.watch(authActionProvider);

    return AuthScaffold(
      title: l10n.resetTitle,
      showBack: true,
      child: _sent
          ? _SentMessage(email: _email.text.trim())
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.resetBody),
                  const SizedBox(height: AppSpacing.lg),
                  FailureBanner(failure: action.failure),
                  AuthTextField(
                    controller: _email,
                    label: l10n.authEmailLabel,
                    icon: Icons.mail_outline_rounded,
                    validate: AuthValidators.email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.done,
                    enabled: !action.isBusy,
                    onSubmitted: _submit,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LoadingButton(
                    label: l10n.resetButton,
                    loading: action.isBusy,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
    );
  }
}

class _SentMessage extends StatelessWidget {
  const _SentMessage({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.mark_email_read_outlined,
            size: 56,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.resetSentTitle,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.resetSentBody(email), textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: () => context.pop(),
            child: Text(l10n.resetBackToSignIn, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
