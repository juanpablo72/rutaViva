import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_names.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_motion.dart';
import '../../../l10n/app_localizations.dart';

/// Branded splash. In Phase 1 it will wait for the auth state instead of a
/// fixed delay.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const displayDuration = Duration(milliseconds: 1200);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
    _timer = Timer(SplashScreen.displayDuration, () {
      if (mounted) context.goNamed(RouteNames.login);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.hero),
        child: ColoredBox(
          color: AppGradients.heroScrim,
          child: Center(
            child: AnimatedOpacity(
              opacity: _visible ? 1 : 0,
              duration: AppMotion.of(context, AppMotion.long),
              curve: AppMotion.curve,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.travel_explore_rounded,
                    size: 72,
                    color: Colors.white,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.appTitle,
                    style: textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.splashTagline,
                    style: textTheme.titleMedium?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
