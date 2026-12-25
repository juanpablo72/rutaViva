import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

/// Provides the [AuthRepository]. Overridden in `main.dart` with the Firebase
/// implementation, and in tests with a fake.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => throw UnimplementedError('Override authRepositoryProvider'),
);

final currentUserProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
);

enum SessionStatus { unknown, signedOut, signedIn }

/// What the router needs to know about the session.
final sessionStatusProvider = Provider<SessionStatus>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user.hasValue) {
    return user.value == null
        ? SessionStatus.signedOut
        : SessionStatus.signedIn;
  }
  return user.hasError ? SessionStatus.signedOut : SessionStatus.unknown;
});
