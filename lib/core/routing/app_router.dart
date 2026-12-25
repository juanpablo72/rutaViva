import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/trips/presentation/home_screen.dart';
import 'route_names.dart';

/// The auth gate: where to go instead of [location], or `null` to stay.
@visibleForTesting
String? authRedirect(SessionStatus session, String location) {
  final onSplash = location == RoutePaths.splash;
  final onAuth = location.startsWith(RoutePaths.login);
  return switch (session) {
    SessionStatus.unknown => onSplash ? null : RoutePaths.splash,
    SessionStatus.signedOut => onAuth ? null : RoutePaths.login,
    SessionStatus.signedIn => onSplash || onAuth ? RoutePaths.home : null,
  };
}

/// App router. Re-evaluates [authRedirect] whenever the session changes, so
/// screens never navigate by hand after signing in or out.
final appRouterProvider = Provider<GoRouter>((ref) {
  final sessionChanges = ValueNotifier(0);
  ref.listen(sessionStatusProvider, (_, _) => sessionChanges.value++);

  final router = GoRouter(
    initialLocation: RoutePaths.splash,
    refreshListenable: sessionChanges,
    redirect: (context, state) =>
        authRedirect(ref.read(sessionStatusProvider), state.matchedLocation),
    routes: [
      GoRoute(
        name: RouteNames.splash,
        path: RoutePaths.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: RouteNames.login,
        path: RoutePaths.login,
        builder: (context, state) => const LoginScreen(),
        routes: [
          GoRoute(
            name: RouteNames.forgotPassword,
            path: RoutePaths.forgotPassword,
            builder: (context, state) => ForgotPasswordScreen(
              initialEmail: switch (state.extra) {
                final String email => email,
                _ => '',
              },
            ),
          ),
        ],
      ),
      GoRoute(
        name: RouteNames.home,
        path: RoutePaths.home,
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            name: RouteNames.settings,
            path: RoutePaths.settings,
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    sessionChanges.dispose();
  });
  return router;
});
