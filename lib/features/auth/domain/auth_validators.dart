enum FieldIssue { empty, invalidEmail, passwordTooShort, passwordTooSimple }

/// Pure validation rules. They return a [FieldIssue] instead of text so the
/// domain stays free of localization.
abstract final class AuthValidators {
  static const minPasswordLength = 8;
  static const maxNameLength = 100;

  static final _email = RegExp(
    r"^[\w.!#$%&'*+/=?^`{|}~-]+@[a-z0-9-]+(\.[a-z0-9-]+)*\.[a-z]{2,}$",
    caseSensitive: false,
  );

  static FieldIssue? name(String value) =>
      value.trim().isEmpty ? FieldIssue.empty : null;

  static FieldIssue? email(String value) {
    final email = value.trim();
    if (email.isEmpty) return FieldIssue.empty;
    return _email.hasMatch(email) ? null : FieldIssue.invalidEmail;
  }

  /// For signing in: older accounts may not meet the current rules.
  static FieldIssue? existingPassword(String value) =>
      value.isEmpty ? FieldIssue.empty : null;

  /// For registering: at least 8 characters, with a letter and a number.
  static FieldIssue? newPassword(String value) {
    if (value.isEmpty) return FieldIssue.empty;
    if (value.length < minPasswordLength) return FieldIssue.passwordTooShort;
    final hasLetter = RegExp(r'\p{L}', unicode: true).hasMatch(value);
    final hasDigit = value.contains(RegExp(r'\d'));
    return hasLetter && hasDigit ? null : FieldIssue.passwordTooSimple;
  }
}
