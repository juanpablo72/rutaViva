import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import '../theme/app_gradients.dart';

/// Hero gradient panel with rounded bottom corners.
///
/// Its [child] sits on [AppGradients.heroScrim] so white text meets the
/// 4.5:1 contrast rule on every gradient stop.
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  static const _radius = BorderRadius.vertical(
    bottom: Radius.circular(AppRadii.cardLarge),
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: AppGradients.hero,
        borderRadius: _radius,
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppGradients.heroScrim,
          borderRadius: _radius,
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: padding,
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              child: IconTheme.merge(
                data: const IconThemeData(color: Colors.white),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
