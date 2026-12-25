import 'package:google_sign_in/google_sign_in.dart';

/// Small seam over [GoogleSignIn] so the repository can be tested.
abstract interface class GoogleIdentityClient {
  /// Shows the Google account picker and returns an ID token for Firebase.
  Future<String> requestIdToken();

  /// Forgets the chosen account, so the picker is shown next time.
  Future<void> signOut();
}

/// Implementation for `google_sign_in` 7.x: a singleton that must be
/// initialized exactly once before any other call. On Android the web client
/// id is read from `google-services.json`.
class PluginGoogleIdentityClient implements GoogleIdentityClient {
  PluginGoogleIdentityClient(this._signIn);

  final GoogleSignIn _signIn;
  Future<void>? _initialization;

  Future<void> _ensureInitialized() async {
    try {
      await (_initialization ??= _signIn.initialize());
    } catch (_) {
      _initialization = null; // Allow a retry.
      rethrow;
    }
  }

  @override
  Future<String> requestIdToken() async {
    await _ensureInitialized();
    final account = await _signIn.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.clientConfigurationError,
        description: 'Google returned no ID token',
      );
    }
    return idToken;
  }

  @override
  Future<void> signOut() async {
    await _ensureInitialized();
    await _signIn.signOut();
  }
}
