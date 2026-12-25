import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';

/// Primary button that swaps its label for a spinner while [loading].
class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.style,
  });

  final String label;

  /// `null` disables the button.
  final VoidCallback? onPressed;
  final bool loading;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: style,
      onPressed: loading ? null : onPressed,
      child: AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.short),
        child: loading
            ? SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  semanticsLabel: label,
                ),
              )
            : Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
