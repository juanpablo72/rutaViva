import 'package:flutter/painting.dart';

import 'app_colors.dart';

abstract final class AppGradients {
  /// Indigo → violet → magenta. Used by headers, hero cards and login.
  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.gradientStart,
      AppColors.gradientMid,
      AppColors.gradientEnd,
    ],
  );

  /// Black at 30 % laid over [hero] behind any text. Without it, white text
  /// fails contrast on the violet and magenta stops (3.6:1 and 2.8:1). With
  /// it, the worst stop reaches 5.4:1. See `docs/DESIGN_SYSTEM.md`.
  static const heroScrim = Color(0x4D000000);
}
