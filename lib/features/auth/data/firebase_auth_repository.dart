import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../core/errors/failure.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import 'auth_error_mapper.dart';
import 'firestore_user_data_source.dart';
import 'google_identity_client.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required this._auth,
    required this._google,
    required this._userData,
  });

  final FirebaseAuth _auth;
  final GoogleIdentityClient _google;
  final FirestoreUserDataSource _userData;

  /// `userChanges` (not `authStateChanges`) also reports the display name
  /// set right after registering.
  @override
  Stream<AppUser?> watchUser() => _auth.userChanges().map(_toUser).distinct();

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() async {
        await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        await ensureProfile();
      });

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    // The account exists from here on: a failure saving the name must not be
    // reported as a failed registration.
    await _bestEffort(
      () async => credential.user?.updateDisplayName(name.trim()),
    );
    await _createProfile(displayName: name);
  });

  @override
  Future<void> signInWithGoogle() => _guard(() async {
    await _auth.signInWithCredential(await _googleCredential());
    await ensureProfile();
  });

  @override
  Future<void> sendPasswordReset({
    required String email,
    required String languageCode,
  }) => _guard(() async {
    await _auth.setLanguageCode(languageCode);
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found') rethrow;
    }
  });

  @override
  Future<void> ensureProfile() => _createProfile();

  @override
  Future<void> signOut() => _guard(() async {
    final usesGoogle =
        _toUser(_auth.currentUser)?.methods.contains(SignInMethod.google) ??
        false;
    await _auth.signOut();
    if (usesGoogle) await _bestEffort(_google.signOut);
  });

  /// Always re-authenticates first. Firebase only deletes accounts with a
  /// recent sign-in, and finding that out after erasing the data would leave
  /// an empty account behind. The data goes before the account because the
  /// security rules need a signed-in user.
  @override
  Future<void> deleteAccount({String? password}) => _guard(() async {
    final user = _auth.currentUser;
    final appUser = _toUser(user);
    if (user == null || appUser == null) {
      throw const AuthFailure(AuthFailureReason.sessionExpired);
    }

    final AuthCredential credential;
    if (appUser.hasPassword) {
      if (password == null || password.isEmpty) {
        throw const AuthFailure(AuthFailureReason.requiresRecentLogin);
      }
      credential = EmailAuthProvider.credential(
        email: appUser.email,
        password: password,
      );
    } else {
      credential = await _googleCredential();
    }
    await user.reauthenticateWithCredential(credential);

    await _userData.deleteAll(user.uid);
    await user.delete();
    if (appUser.methods.contains(SignInMethod.google)) {
      await _bestEffort(_google.signOut);
    }
  });

  Future<AuthCredential> _googleCredential() async =>
      GoogleAuthProvider.credential(idToken: await _google.requestIdToken());

  /// Offline or misconfigured Firestore must not block signing in; the
  /// profile is retried on the next sign-in or app start.
  Future<void> _createProfile({String? displayName}) => _bestEffort(() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _userData.createProfileIfMissing(
      uid: user.uid,
      email: user.email ?? '',
      displayName: displayName ?? user.displayName ?? '',
    );
  });

  Future<void> _bestEffort(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (e) {
      debugPrint('Auth: non-critical step failed: $e');
    }
  }

  Future<void> _guard(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (e, stackTrace) {
      // Google configuration errors may look like "canceled", so the original
      // error is always logged in debug builds.
      if (kDebugMode) debugPrint('Auth: $e');
      Error.throwWithStackTrace(mapAuthError(e), stackTrace);
    }
  }

  static AppUser? _toUser(User? user) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      methods: {
        for (final info in user.providerData)
          if (info.providerId == EmailAuthProvider.PROVIDER_ID)
            SignInMethod.password
          else if (info.providerId == GoogleAuthProvider.PROVIDER_ID)
            SignInMethod.google,
      },
    );
  }
}
