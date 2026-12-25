import '../../l10n/app_localizations.dart';
import 'failure.dart';

/// Localized, user-friendly text for a [Failure].
String failureMessage(AppLocalizations l10n, Failure failure) {
  return switch (failure) {
    NetworkFailure() => l10n.errorNetwork,
    PermissionFailure() => l10n.errorPermission,
    UnexpectedFailure() => l10n.errorUnexpected,
    AuthFailure(:final reason) => switch (reason) {
      AuthFailureReason.invalidCredentials => l10n.errorInvalidCredentials,
      AuthFailureReason.emailInUse => l10n.errorEmailInUse,
      AuthFailureReason.invalidEmail => l10n.validationEmailInvalid,
      AuthFailureReason.weakPassword => l10n.errorWeakPassword,
      AuthFailureReason.userDisabled => l10n.errorUserDisabled,
      AuthFailureReason.tooManyRequests => l10n.errorTooManyRequests,
      AuthFailureReason.requiresRecentLogin => l10n.errorRequiresRecentLogin,
      AuthFailureReason.userMismatch => l10n.errorUserMismatch,
      AuthFailureReason.differentProvider => l10n.errorDifferentProvider,
      AuthFailureReason.providerDisabled => l10n.errorProviderDisabled,
      AuthFailureReason.sessionExpired => l10n.errorSessionExpired,
      AuthFailureReason.googleUnavailable => l10n.errorGoogleUnavailable,
      AuthFailureReason.cancelled => l10n.errorCancelled,
    },
  };
}
