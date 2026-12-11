import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_viva/core/theme/app_colors.dart';
import 'package:ruta_viva/core/theme/app_gradients.dart';
import 'package:ruta_viva/core/theme/app_theme.dart';
import 'package:ruta_viva/core/theme/app_typography.dart';

/// WCAG 2.x contrast ratio between two opaque colors.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('AppTheme', () {
    test('light and dark use the right brightness and brand primary', () {
      expect(AppTheme.light.brightness, Brightness.light);
      expect(AppTheme.dark.brightness, Brightness.dark);
      expect(AppTheme.light.colorScheme.primary, AppColors.primary);
      expect(AppTheme.dark.colorScheme.primary, AppColors.primaryLight);
      expect(AppTheme.light.scaffoldBackgroundColor, AppColors.bgLight);
      expect(AppTheme.dark.scaffoldBackgroundColor, AppColors.bgDark);
    });

    test('uses the bundled font, not a runtime-downloaded one', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        expect(
          theme.textTheme.bodyMedium?.fontFamily,
          AppTypography.fontFamily,
        );
      }
    });

    for (final (name, theme) in [
      ('light', AppTheme.light),
      ('dark', AppTheme.dark),
    ]) {
      test('$name scheme: every "on" color passes 4.5:1 text contrast', () {
        final s = theme.colorScheme;
        final pairs = {
          'onPrimary/primary': (s.onPrimary, s.primary),
          'onPrimaryContainer/primaryContainer': (
            s.onPrimaryContainer,
            s.primaryContainer,
          ),
          'onSecondary/secondary': (s.onSecondary, s.secondary),
          'onSecondaryContainer/secondaryContainer': (
            s.onSecondaryContainer,
            s.secondaryContainer,
          ),
          'onTertiary/tertiary': (s.onTertiary, s.tertiary),
          'onError/error': (s.onError, s.error),
          'onSurface/surface': (s.onSurface, s.surface),
          'onSurfaceVariant/surface': (s.onSurfaceVariant, s.surface),
          'onSurfaceVariant/background': (
            s.onSurfaceVariant,
            theme.scaffoldBackgroundColor,
          ),
          'primary/surface': (s.primary, s.surface),
          'error/surface': (s.error, s.surface),
        };
        pairs.forEach((label, pair) {
          expect(
            contrast(pair.$1, pair.$2),
            greaterThanOrEqualTo(4.5),
            reason: '$name $label',
          );
        });
      });

      test('$name scheme: outline passes 3:1 for control boundaries', () {
        final s = theme.colorScheme;
        expect(contrast(s.outline, s.surface), greaterThanOrEqualTo(3));
        expect(
          contrast(s.outline, theme.scaffoldBackgroundColor),
          greaterThanOrEqualTo(3),
        );
      });
    }

    test('white text passes 4.5:1 on every scrimmed hero gradient stop', () {
      for (final stop in AppGradients.hero.colors) {
        final scrimmed = Color.alphaBlend(AppGradients.heroScrim, stop);
        expect(
          contrast(Colors.white, scrimmed),
          greaterThanOrEqualTo(4.5),
          reason: 'stop $stop',
        );
      }
    });

    test('visited pin icon (white on visitedStrong) passes 3:1', () {
      expect(
        contrast(Colors.white, AppColors.visitedStrong),
        greaterThanOrEqualTo(3),
      );
    });
  });
}
