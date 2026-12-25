import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../l10n/app_localizations.dart';
import 'route_illustration.dart';

/// Shared layout of the auth screens: gradient header with the route
/// illustration and a rounded card that overlaps it.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.child,
    this.showBack = false,
  });

  final String title;
  final Widget child;
  final bool showBack;

  static const double _maxCardWidth = 480;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GradientHeader(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxl + AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showBack) const BackButton(color: Colors.white),
                  const RouteIllustration(),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    AppLocalizations.of(context).appTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.medium),
                    layoutBuilder: (current, previous) =>
                        Stack(children: [...previous, ?current]),
                    child: Semantics(
                      key: ValueKey(title),
                      header: true,
                      child: Text(
                        title,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // The card overlaps the header, a signature Aurora layout.
            Transform.translate(
              offset: const Offset(0, -AppSpacing.xxl),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxCardWidth),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        borderRadius: AppRadii.cardLargeRadius,
                        boxShadow: AppShadows.raised,
                      ),
                      child: Material(
                        color: theme.colorScheme.surface,
                        borderRadius: AppRadii.cardLargeRadius,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
