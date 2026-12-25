/// Typed errors that repositories throw. The UI never sees raw exceptions:
/// it turns a [Failure] into text with `failureMessage`.
sealed class Failure implements Exception {
  const Failure();
}

/// The device is offline or the server could not be reached in time.
class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// The server rejected the operation (Firestore security rules).
class PermissionFailure extends Failure {
  const PermissionFailure();
}

/// Anything not mapped to a more specific failure.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure();
}

class AuthFailure extends Failure {
  const AuthFailure(this.reason);

  final AuthFailureReason reason;

  @override
  bool operator ==(Object other) =>
      other is AuthFailure && other.reason == reason;

  @override
  int get hashCode => reason.hashCode;

  @override
  String toString() => 'AuthFailure(${reason.name})';
}

enum AuthFailureReason {
  /// Wrong email or password. Firebase does not say which one, on purpose.
  invalidCredentials,
  emailInUse,
  invalidEmail,
  weakPassword,
  userDisabled,
  tooManyRequests,
  requiresRecentLogin,

  /// Re-authenticated with an account other than the signed-in one.
  userMismatch,

  /// The email is registered with another sign-in method.
  differentProvider,

  /// The sign-in method is not enabled in the Firebase console.
  providerDisabled,
  sessionExpired,

  /// Google Sign-In is misconfigured (SHA fingerprint or web client id).
  googleUnavailable,

  /// The user closed the Google dialog. Not shown as an error.
  cancelled,
}
