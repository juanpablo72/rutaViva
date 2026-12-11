import 'package:flutter/painting.dart';

/// Aurora color tokens. See `docs/DESIGN_SYSTEM.md` for usage and the
/// verified contrast table: every text/background pairing used by the theme
/// is listed there.
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF5B4BFF);
  static const primaryDark = Color(0xFF3A2FC4);

  /// Primary used on dark surfaces (white-on-indigo is too dim there).
  static const primaryLight = Color(0xFF9A8FFF);
  static const secondary = Color(0xFFFF5FA2);
  static const accent = Color(0xFFFFB547);

  // Status
  /// Decorative "visited" color (tints, rings). Never put white text on it.
  static const visited = Color(0xFF12B886);

  /// "Visited" pin fill and any fill that carries a white icon.
  static const visitedStrong = Color(0xFF0E9F6E);
  static const error = Color(0xFFD32F45);
  static const errorOnDark = Color(0xFFFF8A9A);

  // Light theme neutrals
  static const bgLight = Color(0xFFF6F5FF);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const surfaceContainerLight = Color(0xFFEEECFB);
  static const primaryContainerLight = Color(0xFFE6E3FF);
  static const textLight = Color(0xFF1B1B3A);
  static const textMutedLight = Color(0xFF6B6B8D);
  static const outlineLight = Color(0xFF8C8AAE);
  static const outlineVariantLight = Color(0xFFE3E1F5);

  // Dark theme neutrals
  static const bgDark = Color(0xFF0F0E1F);
  static const surfaceDark = Color(0xFF1A1833);
  static const surfaceContainerDark = Color(0xFF24214A);
  static const primaryContainerDark = Color(0xFF2E2870);
  static const textDark = Color(0xFFF4F3FF);
  static const textMutedDark = Color(0xFFA9A7C8);
  static const outlineDark = Color(0xFF6E6B96);
  static const outlineVariantDark = Color(0xFF2E2B52);

  // Hero gradient stops
  static const gradientStart = primary;
  static const gradientMid = Color(0xFFB05CFF);
  static const gradientEnd = secondary;
}
