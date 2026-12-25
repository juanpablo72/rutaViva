import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/auth_validators.dart';

/// Text field with live validation.
///
/// Errors appear only after the user leaves the field (or submits), and from
/// then on update on every keystroke, so nobody is scolded mid-typing. A
/// check mark appears as soon as the value is valid.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    required this.validate,
    this.helper,
    this.obscure = false,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
    this.enabled = true,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final FieldIssue? Function(String value) validate;
  final String? helper;

  /// Password field: hidden text with a show/hide button.
  final bool obscure;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final bool enabled;
  final VoidCallback? onSubmitted;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _live = false;
  bool _hidden = true;

  String? _errorText(AppLocalizations l10n, String? value) {
    return switch (widget.validate(value ?? '')) {
      null => null,
      FieldIssue.empty => l10n.validationRequired,
      FieldIssue.invalidEmail => l10n.validationEmailInvalid,
      FieldIssue.passwordTooShort => l10n.validationPasswordShort,
      FieldIssue.passwordTooSimple => l10n.validationPasswordSimple,
    };
  }

  void _goLive() {
    if (!_live && mounted) setState(() => _live = true);
  }

  Widget? _suffix(AppLocalizations l10n) {
    if (widget.obscure) {
      return IconButton(
        tooltip: _hidden ? l10n.authShowPassword : l10n.authHidePassword,
        icon: Icon(
          _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
        onPressed: () => setState(() => _hidden = !_hidden),
      );
    }
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (context, value, _) => widget.validate(value.text) == null
          ? const ExcludeSemantics(
              child: Icon(
                Icons.check_circle_rounded,
                color: AppColors.visitedStrong,
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) {
        if (!focused && widget.controller.text.isNotEmpty) _goLive();
      },
      child: TextFormField(
        controller: widget.controller,
        enabled: widget.enabled,
        obscureText: widget.obscure && _hidden,
        autocorrect: !widget.obscure && widget.keyboardType == null,
        enableSuggestions: !widget.obscure,
        keyboardType: widget.keyboardType,
        autofillHints: widget.autofillHints,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        maxLength: widget.maxLength,
        autovalidateMode: _live
            ? AutovalidateMode.always
            : AutovalidateMode.disabled,
        validator: (value) {
          final error = _errorText(l10n, value);
          // A failed submit also turns live validation on.
          if (error != null && !_live) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _goLive());
          }
          return error;
        },
        onFieldSubmitted: (_) => widget.onSubmitted?.call(),
        decoration: InputDecoration(
          labelText: widget.label,
          helperText: widget.helper,
          helperMaxLines: 3,
          errorMaxLines: 3,
          counterText: '',
          prefixIcon: Icon(widget.icon),
          suffixIcon: _suffix(l10n),
        ),
      ),
    );
  }
}
