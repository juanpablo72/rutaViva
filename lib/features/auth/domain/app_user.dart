enum SignInMethod { password, google }

/// The signed-in user, independent from Firebase types.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.methods = const {},
  });

  final String uid;
  final String email;
  final String? displayName;

  /// Sign-in methods linked to the account. Decides how to re-authenticate.
  final Set<SignInMethod> methods;

  bool get hasPassword => methods.contains(SignInMethod.password);

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.uid == uid &&
      other.email == email &&
      other.displayName == displayName &&
      other.methods.length == methods.length &&
      other.methods.containsAll(methods);

  @override
  int get hashCode =>
      Object.hash(uid, email, displayName, Object.hashAllUnordered(methods));
}
