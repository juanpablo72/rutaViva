import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ruta_viva/core/errors/failure.dart';
import 'package:ruta_viva/features/auth/data/firebase_auth_repository.dart';
import 'package:ruta_viva/features/auth/data/firestore_user_data_source.dart';
import 'package:ruta_viva/features/auth/domain/app_user.dart';

import 'fake_firebase_auth.dart';

/// Firestore that rejects everything, as with undeployed security rules.
class _BrokenUserData extends FirestoreUserDataSource {
  _BrokenUserData() : super(FakeFirebaseFirestore());

  static final _denied = FirebaseException(
    plugin: 'cloud_firestore',
    code: 'permission-denied',
  );

  @override
  Future<void> createProfileIfMissing({
    required String uid,
    required String email,
    required String displayName,
  }) async => throw _denied;

  @override
  Future<void> deleteAll(String uid) async => throw _denied;
}

void main() {
  late List<String> log;
  late FakeFirebaseAuth auth;
  late FakeGoogleIdentityClient google;
  late FakeFirebaseFirestore firestore;
  late FirebaseAuthRepository repository;

  Matcher failsWith(AuthFailureReason reason) => throwsA(AuthFailure(reason));

  Future<Map<String, dynamic>?> profile() async =>
      (await firestore.doc('users/u1').get()).data();

  FirebaseAuthRepository build([FirestoreUserDataSource? userData]) =>
      FirebaseAuthRepository(
        auth: auth,
        google: google,
        userData: userData ?? FirestoreUserDataSource(firestore),
      );

  setUp(() {
    log = [];
    auth = FakeFirebaseAuth(log);
    google = FakeGoogleIdentityClient(log);
    firestore = FakeFirebaseFirestore();
    repository = build();
  });

  group('session', () {
    test('emits the stored user first, then changes', () async {
      auth.user = FakeUser(auth, displayName: 'Ana');
      final users = <AppUser?>[];
      final subscription = repository.watchUser().listen(users.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      await repository.signOut();
      await pumpEventQueue();

      expect(users, [
        const AppUser(
          uid: 'u1',
          email: 'ana@example.com',
          displayName: 'Ana',
          methods: {SignInMethod.password},
        ),
        null,
      ]);
    });

    test('signing out also forgets the Google account', () async {
      auth.user = FakeUser(auth, providers: ['google.com']);
      await repository.signOut();
      expect(log, ['signOut', 'googleSignOut']);
    });
  });

  group('sign in and register', () {
    test('register trims input and creates the profile', () async {
      await repository.register(
        name: ' Ana ',
        email: ' ana@example.com ',
        password: 'secret123',
      );

      expect(log, ['create ana@example.com']);
      expect(auth.user?.displayName, 'Ana');
      final data = await profile();
      expect(data?['displayName'], 'Ana');
      expect(data?['email'], 'ana@example.com');
      expect(data?['createdAt'], isA<Timestamp>());
    });

    test('an existing profile is never overwritten', () async {
      await firestore.doc('users/u1').set({'displayName': 'Original'});
      await repository.signInWithGoogle();
      expect(await profile(), {'displayName': 'Original'});
    });

    test('Google sign-in creates the profile from the account', () async {
      await repository.signInWithGoogle();
      expect(log, ['googleToken', 'credential google.com']);
      expect((await profile())?['displayName'], 'Ana G');
    });

    test('a Firestore failure does not block signing in', () async {
      repository = build(_BrokenUserData());
      await repository.signIn(email: 'ana@example.com', password: 'x');
      expect(auth.user, isNotNull);
    });

    test('errors become typed failures', () async {
      auth.error = FirebaseAuthException(code: 'invalid-credential');
      await expectLater(
        repository.signIn(email: 'ana@example.com', password: 'x'),
        failsWith(AuthFailureReason.invalidCredentials),
      );

      google.error = const GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
      );
      await expectLater(
        repository.signInWithGoogle(),
        failsWith(AuthFailureReason.cancelled),
      );
    });
  });

  group('password reset', () {
    test('uses the app language', () async {
      await repository.sendPasswordReset(
        email: 'ana@example.com ',
        languageCode: 'es',
      );
      expect(log, ['language es', 'reset ana@example.com']);
    });

    test('does not reveal that an account is missing', () async {
      auth.error = FirebaseAuthException(code: 'user-not-found');
      await repository.sendPasswordReset(
        email: 'nobody@example.com',
        languageCode: 'es',
      );
    });
  });

  group('delete account', () {
    setUp(() async {
      final trip = firestore.doc('users/u1/trips/t1');
      await firestore.doc('users/u1').set({'displayName': 'Ana'});
      await trip.set({'name': 'Bogotá'});
      for (final name in FirestoreUserDataSource.tripSubcollections) {
        await trip.collection(name).add({'x': 1});
      }
      await firestore.doc('users/other').set({'displayName': 'Other'});
    });

    Future<int> remaining() async {
      var count = await profile() == null ? 0 : 1;
      final trip = firestore.doc('users/u1/trips/t1');
      if ((await trip.get()).exists) count++;
      for (final name in FirestoreUserDataSource.tripSubcollections) {
        count += (await trip.collection(name).get()).size;
      }
      return count;
    }

    test('re-authenticates, then erases data and account', () async {
      auth.user = FakeUser(auth);
      await repository.deleteAccount(password: 'secret123');

      expect(log, ['reauth password', 'deleteUser']);
      expect(await remaining(), 0);
      expect((await firestore.doc('users/other').get()).exists, isTrue);
    });

    test('Google accounts confirm with Google', () async {
      auth.user = FakeUser(auth, providers: ['google.com']);
      await repository.deleteAccount();
      expect(log, [
        'googleToken',
        'reauth google.com',
        'deleteUser',
        'googleSignOut',
      ]);
      expect(await remaining(), 0);
    });

    test('a wrong password deletes nothing', () async {
      auth.user = FakeUser(auth)
        ..reauthError = FirebaseAuthException(code: 'invalid-credential');
      await expectLater(
        repository.deleteAccount(password: 'bad'),
        failsWith(AuthFailureReason.invalidCredentials),
      );
      expect(log, ['reauth password']);
      expect(await remaining(), 5);
    });

    test('a missing password asks to re-authenticate', () async {
      auth.user = FakeUser(auth);
      await expectLater(
        repository.deleteAccount(),
        failsWith(AuthFailureReason.requiresRecentLogin),
      );
      expect(await remaining(), 5);
    });

    test('the account survives if the data could not be erased', () async {
      auth.user = FakeUser(auth);
      repository = build(_BrokenUserData());
      await expectLater(
        repository.deleteAccount(password: 'secret123'),
        throwsA(isA<PermissionFailure>()),
      );
      expect(log, isNot(contains('deleteUser')));
    });
  });
}
