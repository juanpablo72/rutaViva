import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ruta_viva/core/errors/failure.dart';
import 'package:ruta_viva/core/errors/failure_messages.dart';
import 'package:ruta_viva/features/auth/data/auth_error_mapper.dart';
import 'package:ruta_viva/l10n/app_localizations.dart';

void main() {
  const codes = {
    'invalid-credential': AuthFailureReason.invalidCredentials,
    'wrong-password': AuthFailureReason.invalidCredentials,
    'user-not-found': AuthFailureReason.invalidCredentials,
    'email-already-in-use': AuthFailureReason.emailInUse,
    'invalid-email': AuthFailureReason.invalidEmail,
    'weak-password': AuthFailureReason.weakPassword,
    'user-disabled': AuthFailureReason.userDisabled,
    'too-many-requests': AuthFailureReason.tooManyRequests,
    'requires-recent-login': AuthFailureReason.requiresRecentLogin,
    'user-mismatch': AuthFailureReason.userMismatch,
    'operation-not-allowed': AuthFailureReason.providerDisabled,
  };
  codes.forEach((code, reason) {
    test('FirebaseAuth $code maps to ${reason.name}', () {
      expect(
        mapAuthError(FirebaseAuthException(code: code)),
        AuthFailure(reason),
      );
    });
  });

  test('connectivity problems map to NetworkFailure', () {
    for (final error in [
      FirebaseAuthException(code: 'network-request-failed'),
      FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      TimeoutException('slow'),
    ]) {
      expect(mapAuthError(error), isA<NetworkFailure>(), reason: '$error');
    }
  });

  test('rejected by security rules maps to PermissionFailure', () {
    expect(
      mapAuthError(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      ),
      isA<PermissionFailure>(),
    );
  });

  test('Authentication not set up maps to providerDisabled', () {
    expect(
      mapAuthError(
        FirebaseAuthException(
          code: 'internal-error',
          message: 'An internal error: CONFIGURATION_NOT_FOUND',
        ),
      ),
      const AuthFailure(AuthFailureReason.providerDisabled),
    );
  });

  test('Google errors', () {
    Failure map(GoogleSignInExceptionCode code) =>
        mapAuthError(GoogleSignInException(code: code));

    expect(
      map(GoogleSignInExceptionCode.canceled),
      const AuthFailure(AuthFailureReason.cancelled),
    );
    expect(
      map(GoogleSignInExceptionCode.clientConfigurationError),
      const AuthFailure(AuthFailureReason.googleUnavailable),
    );
  });

  test('unknown errors map to UnexpectedFailure', () {
    expect(
      mapAuthError(FirebaseAuthException(code: 'brand-new-code')),
      isA<UnexpectedFailure>(),
    );
    expect(mapAuthError(StateError('x')), isA<UnexpectedFailure>());
  });

  test('every failure has its own message in each language', () {
    final failures = <Failure>[
      const NetworkFailure(),
      const PermissionFailure(),
      const UnexpectedFailure(),
      ...AuthFailureReason.values.map(AuthFailure.new),
    ];
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      final messages = {for (final f in failures) failureMessage(l10n, f)};
      expect(messages, hasLength(failures.length), reason: '$locale');
    }
  });
}
