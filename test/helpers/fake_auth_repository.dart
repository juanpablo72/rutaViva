import 'dart:async';

import 'package:ruta_viva/core/errors/failure.dart';
import 'package:ruta_viva/features/auth/domain/app_user.dart';
import 'package:ruta_viva/features/auth/domain/auth_repository.dart';

const testUser = AppUser(
  uid: 'u1',
  email: 'ana@example.com',
  displayName: 'Ana',
  methods: {SignInMethod.password},
);

/// In-memory [AuthRepository] for widget tests. Set [failure] to make the
/// next calls fail, or [gate] to keep them pending.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.user});

  AppUser? user;
  Failure? failure;
  Completer<void>? gate;
  final calls = <String>[];
  final _changes = StreamController<AppUser?>.broadcast();

  Future<void> _call(String name, {AppUser? Function()? newUser}) async {
    calls.add(name);
    await gate?.future;
    if (failure case final failure?) throw failure;
    if (newUser != null) {
      user = newUser();
      _changes.add(user);
    }
  }

  @override
  Stream<AppUser?> watchUser() async* {
    yield user;
    yield* _changes.stream;
  }

  @override
  Future<void> signIn({required String email, required String password}) =>
      _call('signIn $email $password', newUser: () => testUser);

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) => _call('register $name $email $password', newUser: () => testUser);

  @override
  Future<void> signInWithGoogle() => _call('google', newUser: () => testUser);

  @override
  Future<void> sendPasswordReset({
    required String email,
    required String languageCode,
  }) => _call('reset $email $languageCode');

  @override
  Future<void> ensureProfile() async {}

  @override
  Future<void> signOut() => _call('signOut', newUser: () => null);

  @override
  Future<void> deleteAccount({String? password}) =>
      _call('delete $password', newUser: () => null);
}
