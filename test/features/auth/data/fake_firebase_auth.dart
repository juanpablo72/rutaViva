import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_viva/features/auth/data/google_identity_client.dart';

/// Hand-written fakes with just what `FirebaseAuthRepository` uses. [log]
/// is shared so tests can check the order of operations.
class FakeFirebaseAuth extends Fake implements FirebaseAuth {
  FakeFirebaseAuth(this.log);

  final List<String> log;
  final _changes = StreamController<User?>.broadcast();
  FakeUser? user;
  FirebaseAuthException? error;

  @override
  User? get currentUser => user;

  @override
  Stream<User?> userChanges() async* {
    yield user;
    yield* _changes.stream;
  }

  void emit() => _changes.add(user);

  Future<UserCredential> _signIn(String entry, FakeUser newUser) async {
    log.add(entry);
    if (error case final error?) throw error;
    user = newUser;
    emit();
    return FakeUserCredential(newUser);
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) => _signIn('signIn $email', FakeUser(this, email: email));

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) => _signIn('create $email', FakeUser(this, email: email));

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) =>
      _signIn(
        'credential ${credential.providerId}',
        FakeUser(this, providers: ['google.com'], displayName: 'Ana G'),
      );

  @override
  Future<void> setLanguageCode(String? languageCode) async =>
      log.add('language $languageCode');

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    ActionCodeSettings? actionCodeSettings,
  }) async {
    log.add('reset $email');
    if (error case final error?) throw error;
  }

  @override
  Future<void> signOut() async {
    log.add('signOut');
    user = null;
    emit();
  }
}

class FakeUserCredential extends Fake implements UserCredential {
  FakeUserCredential(this.user);

  @override
  final User user;
}

class FakeUser extends Fake implements User {
  FakeUser(
    this._auth, {
    this.email = 'ana@example.com',
    this.displayName,
    this.providers = const ['password'],
  });

  final FakeFirebaseAuth _auth;
  final List<String> providers;
  FirebaseAuthException? reauthError;
  FirebaseAuthException? updateNameError;

  @override
  String get uid => 'u1';

  @override
  final String email;

  @override
  String? displayName;

  @override
  List<UserInfo> get providerData => [
    for (final id in providers) FakeUserInfo(id),
  ];

  @override
  Future<void> updateDisplayName(String? displayName) async {
    if (updateNameError case final error?) throw error;
    this.displayName = displayName;
    _auth.emit();
  }

  @override
  Future<UserCredential> reauthenticateWithCredential(
    AuthCredential credential,
  ) async {
    _auth.log.add('reauth ${credential.providerId}');
    if (reauthError case final error?) throw error;
    return FakeUserCredential(this);
  }

  @override
  Future<void> delete() async {
    _auth.log.add('deleteUser');
    _auth.user = null;
    _auth.emit();
  }
}

class FakeUserInfo extends Fake implements UserInfo {
  FakeUserInfo(this.providerId);

  @override
  final String providerId;
}

class FakeGoogleIdentityClient implements GoogleIdentityClient {
  FakeGoogleIdentityClient(this.log);

  final List<String> log;
  Exception? error;

  @override
  Future<String> requestIdToken() async {
    log.add('googleToken');
    if (error case final error?) throw error;
    return 'id-token';
  }

  @override
  Future<void> signOut() async => log.add('googleSignOut');
}
