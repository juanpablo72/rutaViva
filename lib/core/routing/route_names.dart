/// Route names and paths. Navigate by name (`context.goNamed`) so paths can
/// change without touching screens.
abstract final class RouteNames {
  static const splash = 'splash';
  static const login = 'login';
  static const forgotPassword = 'forgot-password';
  static const home = 'home';
  static const settings = 'settings';
}

abstract final class RoutePaths {
  static const splash = '/splash';
  static const login = '/login';

  /// Nested under [login], so the full path is `/login/forgot-password`.
  static const forgotPassword = 'forgot-password';
  static const home = '/home';

  /// Nested under [home], so the full path is `/home/settings`.
  static const settings = 'settings';
}
