import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../domain/auth_repository.dart';
import 'auth_providers.dart';

enum AuthAction { email, google, resetPassword, signOut, deleteAccount }

class AuthActionState {
  const AuthActionState({this.running, this.failure});

  /// The action in progress, so only its button shows a spinner.
  final AuthAction? running;
  final Failure? failure;

  bool get isBusy => running != null;
}

/// Runs one auth action at a time and exposes its progress and failure.
/// Screens must `watch` it: it is disposed when nobody listens.
final authActionProvider =
    NotifierProvider.autoDispose<AuthActionController, AuthActionState>(
      AuthActionController.new,
    );

class AuthActionController extends Notifier<AuthActionState> {
  @override
  AuthActionState build() => const AuthActionState();

  /// Returns whether [operation] succeeded.
  Future<bool> run(
    AuthAction action,
    Future<void> Function(AuthRepository repository) operation,
  ) async {
    if (state.isBusy) return false;
    state = AuthActionState(running: action);

    Failure? failure;
    try {
      await operation(ref.read(authRepositoryProvider));
    } on Failure catch (e) {
      failure = e;
    } catch (_) {
      failure = const UnexpectedFailure();
    }

    // Closing the Google dialog is a choice, not an error to report.
    final cancelled = failure == const AuthFailure(AuthFailureReason.cancelled);
    if (ref.mounted) {
      state = AuthActionState(failure: cancelled ? null : failure);
    }
    return failure == null;
  }

  void clearFailure() {
    if (state.failure != null) state = const AuthActionState();
  }
}
