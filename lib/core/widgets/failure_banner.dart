import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../errors/failure.dart';
import '../errors/failure_messages.dart';
import '../theme/app_dimens.dart';
import '../theme/app_motion.dart';

/// Inline error message that expands when [failure] is set. Announced by
/// screen readers as soon as it appears.
class FailureBanner extends StatelessWidget {
  const FailureBanner({super.key, required this.failure});

  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    final failure = this.failure;
    final scheme = Theme.of(context).colorScheme;

    return AnimatedSize(
      duration: AppMotion.of(context, AppMotion.medium),
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: failure == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Semantics(
                liveRegion: true,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: scheme.error),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Icon(
                          failure is NetworkFailure
                              ? Icons.wifi_off_rounded
                              : Icons.error_outline_rounded,
                          color: scheme.error,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            failureMessage(
                              AppLocalizations.of(context),
                              failure,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
