import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/errors/failure.dart';

/// Turns SDK exceptions into a [Failure].
Failure mapAuthError(Object error) {
  return switch (error) {
    Failure() => error,
    FirebaseAuthException() => _mapFirebaseAuth(error),
    GoogleSignInException() => _mapGoogle(error),
    FirebaseException(code: 'unavailable' || 'deadline-exceeded') ||
    TimeoutException() => const NetworkFailure(),
    FirebaseException(code: 'permission-denied') => const PermissionFailure(),
    _ => const UnexpectedFailure(),
  };
}

Failure _mapFirebaseAuth(FirebaseAuthException error) {
  // Returned when Authentication was never set up in the Firebase console.
  if (error.message?.contains('CONFIGURATION_NOT_FOUND') ?? false) {
    return const AuthFailure(AuthFailureReason.providerDisabled);
  }
  final reason = switch (error.code) {
    'network-request-failed' => null,
    // With email enumeration protection (the default) Firebase only sends
    // invalid-credential; the other codes come from older projects.
    'invalid-credential' ||
    'invalid-login-credentials' ||
    'wrong-password' ||
    'user-not-found' => AuthFailureReason.invalidCredentials,
    'email-already-in-use' => AuthFailureReason.emailInUse,
    'invalid-email' => AuthFailureReason.invalidEmail,
    'weak-password' ||
    'password-does-not-meet-requirements' => AuthFailureReason.weakPassword,
    'user-disabled' => AuthFailureReason.userDisabled,
    'too-many-requests' => AuthFailureReason.tooManyRequests,
    'requires-recent-login' => AuthFailureReason.requiresRecentLogin,
    'user-mismatch' => AuthFailureReason.userMismatch,
    'account-exists-with-different-credential' =>
      AuthFailureReason.differentProvider,
    'operation-not-allowed' => AuthFailureReason.providerDisabled,
    'user-token-expired' ||
    'invalid-user-token' ||
    'no-current-user' => AuthFailureReason.sessionExpired,
    _ => null,
  };
  if (reason != null) return AuthFailure(reason);
  return error.code == 'network-request-failed'
      ? const NetworkFailure()
      : const UnexpectedFailure();
}

Failure _mapGoogle(GoogleSignInException error) {
  return switch (error.code) {
    GoogleSignInExceptionCode.canceled ||
    GoogleSignInExceptionCode.interrupted => const AuthFailure(
      AuthFailureReason.cancelled,
    ),
    GoogleSignInExceptionCode.clientConfigurationError ||
    GoogleSignInExceptionCode.providerConfigurationError => const AuthFailure(
      AuthFailureReason.googleUnavailable,
    ),
    GoogleSignInExceptionCode.userMismatch => const AuthFailure(
      AuthFailureReason.userMismatch,
    ),
    _ => const UnexpectedFailure(),
  };
}
