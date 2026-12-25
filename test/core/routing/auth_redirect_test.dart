import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_viva/core/routing/app_router.dart';
import 'package:ruta_viva/features/auth/presentation/auth_providers.dart';

void main() {
  const cases = [
    (SessionStatus.unknown, '/splash', null),
    (SessionStatus.unknown, '/home', '/splash'),
    (SessionStatus.signedOut, '/splash', '/login'),
    (SessionStatus.signedOut, '/home/settings', '/login'),
    (SessionStatus.signedOut, '/login', null),
    (SessionStatus.signedOut, '/login/forgot-password', null),
    (SessionStatus.signedIn, '/splash', '/home'),
    (SessionStatus.signedIn, '/login', '/home'),
    (SessionStatus.signedIn, '/login/forgot-password', '/home'),
    (SessionStatus.signedIn, '/home/settings', null),
  ];
  for (final (session, location, expected) in cases) {
    test('${session.name} at $location goes to ${expected ?? 'same'}', () {
      expect(authRedirect(session, location), expected);
    });
  }
}
