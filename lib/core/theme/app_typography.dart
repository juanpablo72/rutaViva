import 'package:material_ui/material_ui.dart';

/// Type scale built on the bundled Plus Jakarta Sans font
/// (`assets/fonts`, SIL Open Font License). The font is bundled instead of
/// downloaded at runtime so text renders correctly offline.
abstract final class AppTypography {
  static const fontFamily = 'PlusJakartaSans';

  static TextTheme textTheme(Color text, Color muted) {
    TextStyle style(
      double size,
      FontWeight weight, {
      double height = 1.3,
      double spacing = 0,
      Color? color,
    }) {
      return TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: spacing,
        color: color ?? text,
      );
    }

    return TextTheme(
      displayLarge: style(48, FontWeight.w800, height: 1.1, spacing: -1),
      displayMedium: style(40, FontWeight.w800, height: 1.1, spacing: -0.8),
      displaySmall: style(34, FontWeight.w700, height: 1.15, spacing: -0.5),
      headlineLarge: style(30, FontWeight.w700, height: 1.2, spacing: -0.4),
      headlineMedium: style(26, FontWeight.w700, height: 1.2, spacing: -0.3),
      headlineSmall: style(22, FontWeight.w700, height: 1.25),
      titleLarge: style(20, FontWeight.w700),
      titleMedium: style(16, FontWeight.w600),
      titleSmall: style(14, FontWeight.w600),
      bodyLarge: style(16, FontWeight.w400, height: 1.5),
      bodyMedium: style(14, FontWeight.w400, height: 1.5),
      bodySmall: style(12, FontWeight.w500, height: 1.4, color: muted),
      labelLarge: style(15, FontWeight.w700, spacing: 0.1),
      labelMedium: style(13, FontWeight.w600, spacing: 0.2),
      labelSmall: style(11, FontWeight.w600, spacing: 0.3, color: muted),
    );
  }
}
