import 'app_user.dart';

/// Authentication and account lifecycle.
///
/// Every method throws a `Failure` (see `core/errors/failure.dart`) when it
/// does not succeed.
abstract interface class AuthRepository {
  /// Emits the current user right away and on every change. The session is
  /// stored on the device, so this also works offline.
  Stream<AppUser?> watchUser();

  Future<void> signIn({required String email, required String password});

  Future<void> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signInWithGoogle();

  /// Sends the reset email in [languageCode]. Completes normally when the
  /// email has no account, so the app never reveals who is registered.
  Future<void> sendPasswordReset({
    required String email,
    required String languageCode,
  });

  /// Creates `users/{uid}` if it is missing. Best effort: never throws.
  Future<void> ensureProfile();

  Future<void> signOut();

  /// Re-authenticates, then deletes the user's data and the account.
  ///
  /// [password] is required for accounts that have one; other accounts
  /// confirm through Google.
  Future<void> deleteAccount({String? password});
}
