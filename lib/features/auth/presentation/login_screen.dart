import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_names.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/widgets/failure_banner.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_validators.dart';
import 'auth_action_controller.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/google_button.dart';

/// Sign in and registration in one card. There is no navigation on success:
/// the router reacts to the session change.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _formKey = GlobalKey<FormState>();
  bool _registering = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _toggleMode() {
    ref.read(authActionProvider.notifier).clearFailure();
    setState(() {
      _registering = !_registering;
      // A new form drops old error messages; the typed text is kept.
      _formKey = GlobalKey<FormState>();
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(authActionProvider.notifier)
        .run(
          AuthAction.email,
          (repository) => _registering
              ? repository.register(
                  name: _name.text,
                  email: _email.text,
                  password: _password.text,
                )
              : repository.signIn(email: _email.text, password: _password.text),
        );
  }

  Future<void> _google() async {
    FocusScope.of(context).unfocus();
    await ref
        .read(authActionProvider.notifier)
        .run(AuthAction.google, (repository) => repository.signInWithGoogle());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final action = ref.watch(authActionProvider);
    final enabled = !action.isBusy;

    return AuthScaffold(
      title: _registering ? l10n.registerTitle : l10n.loginTitle,
      child: AnimatedSize(
        duration: AppMotion.of(context, AppMotion.medium),
        curve: AppMotion.curve,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FailureBanner(failure: action.failure),
            _buildForm(l10n, enabled),
            if (_registering)
              const SizedBox(height: AppSpacing.lg)
            else
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: enabled
                      ? () => context.goNamed(
                          RouteNames.forgotPassword,
                          extra: _email.text.trim(),
                        )
                      : null,
                  child: Text(l10n.authForgotPassword),
                ),
              ),
            LoadingButton(
              label: _registering
                  ? l10n.authRegisterButton
                  : l10n.authSignInButton,
              loading: action.running == AuthAction.email,
              onPressed: enabled ? _submit : null,
            ),
            const SizedBox(height: AppSpacing.md),
            const _OrDivider(),
            const SizedBox(height: AppSpacing.md),
            GoogleButton(
              label: l10n.authGoogleButton,
              loading: action.running == AuthAction.google,
              onPressed: enabled ? _google : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: enabled ? _toggleMode : null,
              child: Text(
                _registering
                    ? l10n.authSwitchToSignIn
                    : l10n.authSwitchToRegister,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations l10n, bool enabled) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          children: [
            if (_registering) ...[
              AuthTextField(
                controller: _name,
                label: l10n.authNameLabel,
                icon: Icons.person_outline_rounded,
                validate: AuthValidators.name,
                autofillHints: const [AutofillHints.name],
                textCapitalization: TextCapitalization.words,
                maxLength: AuthValidators.maxNameLength,
                enabled: enabled,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            AuthTextField(
              controller: _email,
              label: l10n.authEmailLabel,
              icon: Icons.mail_outline_rounded,
              validate: AuthValidators.email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              enabled: enabled,
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              controller: _password,
              label: l10n.authPasswordLabel,
              icon: Icons.lock_outline_rounded,
              validate: _registering
                  ? AuthValidators.newPassword
                  : AuthValidators.existingPassword,
              helper: _registering ? l10n.authPasswordHelper : null,
              obscure: true,
              autofillHints: [
                _registering
                    ? AutofillHints.newPassword
                    : AutofillHints.password,
              ],
              textInputAction: TextInputAction.done,
              enabled: enabled,
              onSubmitted: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            AppLocalizations.of(context).authDivider,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
