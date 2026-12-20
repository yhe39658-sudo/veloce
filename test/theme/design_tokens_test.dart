import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/theme/app_theme.dart';
import 'package:workout_timer/utils/dimensions.dart';

/// Design-token existence tests — guardrail for Phase A consistency work.
///
/// These tests ensure that:
/// 1. All radius tokens exist in AppDimensions with correct values
/// 2. AppThemeData has the isDark field working correctly
/// 3. New convenience getters (onAccentColor, shadowColor, dragHandleColor) exist
/// 4. Dark mode derivation produces isDark == true
void main() {
  group('AppDimensions radius tokens', () {
    test('all consolidated radius tokens exist with correct values', () {
      expect(AppDimensions.radiusXxs, 3.0);
      expect(AppDimensions.radiusSm, 4.0);
      expect(AppDimensions.radiusMd, 8.0);
      expect(AppDimensions.radiusLg, 12.0);
      expect(AppDimensions.radiusXl, 16.0);
      expect(AppDimensions.radiusChip, 20.0);
      expect(AppDimensions.radiusSheet, 24.0);
      expect(AppDimensions.radiusPill, 28.0);
    });

    test('screenPadding token exists', () {
      expect(AppDimensions.screenPadding, 20.0);
    });
  });

  group('AppThemeData isDark field', () {
    test('Veloce theme is dark-only (isDark == true)', () {
      for (final theme in allThemes) {
        expect(
          theme.isDark,
          isTrue,
          reason: '${theme.name} should use the near-black dark palette',
        );
      }
    });

    test('dark variant has isDark == true', () {
      for (final theme in allThemes) {
        expect(
          theme.dark.isDark,
          isTrue,
          reason: '${theme.name}.dark should have isDark == true',
        );
      }
    });

    test('toThemeData() produces correct brightness for light and dark', () {
      final light = amberGoldTheme.toThemeData();
      final dark = amberGoldTheme.dark.toThemeData();

      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
    });
  });

  group('AppThemeData convenience getters', () {
    test('onAccentColor returns white', () {
      expect(amberGoldTheme.onAccentColor, Colors.white);
      expect(amberGoldTheme.dark.onAccentColor, Colors.white);
    });

    test('shadowColor is derived from textColor', () {
      // Light: textColor is #212121 → alpha 0.12
      final lightShadow = amberGoldTheme.shadowColor;
      expect(lightShadow, amberGoldTheme.textColor.withValues(alpha: 0.12));

      // Dark: textColor is #E8E8E8 → alpha 0.12
      final darkShadow = amberGoldTheme.dark.shadowColor;
      expect(darkShadow, amberGoldTheme.dark.textColor.withValues(alpha: 0.12));
    });

    test('dragHandleColor equals dividerColor', () {
      expect(amberGoldTheme.dragHandleColor, amberGoldTheme.dividerColor);
      expect(
        amberGoldTheme.dark.dragHandleColor,
        amberGoldTheme.dark.dividerColor,
      );
    });
  });

  // ==========================================================================
  // Phase B Wave 0 — Foundation tokens
  // ==========================================================================

  group('Surface hierarchy tokens (3-tier depth system)', () {
    test('surfaceColorRaised exists on all light themes', () {
      for (final theme in allThemes) {
        expect(
          theme.surfaceColorRaised,
          isNotNull,
          reason: '${theme.name} must define surfaceColorRaised',
        );
      }
    });

    test('surfaceColorRaised exists on all dark themes', () {
      for (final theme in allThemes) {
        expect(
          theme.dark.surfaceColorRaised,
          isNotNull,
          reason: '${theme.name}.dark must define surfaceColorRaised',
        );
      }
    });

    test('surfaceColorOverlay exists on all light themes', () {
      for (final theme in allThemes) {
        expect(
          theme.surfaceColorOverlay,
          isNotNull,
          reason: '${theme.name} must define surfaceColorOverlay',
        );
      }
    });

    test('surfaceColorOverlay exists on all dark themes', () {
      for (final theme in allThemes) {
        expect(
          theme.dark.surfaceColorOverlay,
          isNotNull,
          reason: '${theme.name}.dark must define surfaceColorOverlay',
        );
      }
    });

    test('scrimColor exists on all light themes', () {
      for (final theme in allThemes) {
        expect(
          theme.scrimColor,
          isNotNull,
          reason: '${theme.name} must define scrimColor',
        );
      }
    });

    test('scrimColor exists on all dark themes', () {
      for (final theme in allThemes) {
        expect(
          theme.dark.scrimColor,
          isNotNull,
          reason: '${theme.name}.dark must define scrimColor',
        );
      }
    });

    test('Veloce scrimColor is dark enough for modal readability', () {
      for (final theme in allThemes) {
        expect(
          (theme.dark.scrimColor.a * 255).round(),
          greaterThan(190),
          reason: '${theme.name}.dark scrim should be opaque for readability',
        );
      }
    });
  });

  group('Extended semantic colors', () {
    test('Veloce warningColor uses the single accent orange', () {
      for (final theme in allThemes) {
        expect(
          theme.warningColor,
          VeloceBrand.orange,
          reason: '${theme.name} should use Veloce orange as warning accent',
        );
      }
    });

    test('Veloce infoColor is a neutral warm grey', () {
      for (final theme in allThemes) {
        expect(theme.infoColor, const Color(0xFFBDB8B0));
      }
    });

    test('Veloce dark warningColor stays Veloce orange', () {
      for (final theme in allThemes) {
        expect(theme.dark.warningColor, VeloceBrand.orange);
      }
    });

    test('Veloce dark infoColor stays neutral', () {
      for (final theme in allThemes) {
        expect(theme.dark.infoColor, const Color(0xFFBDB8B0));
      }
    });

    test('highlightColor exists on all light themes', () {
      for (final theme in allThemes) {
        expect(
          theme.highlightColor,
          isNotNull,
          reason: '${theme.name} must define highlightColor',
        );
      }
    });

    test('highlightColor exists on all dark themes', () {
      for (final theme in allThemes) {
        expect(
          theme.dark.highlightColor,
          isNotNull,
          reason: '${theme.name}.dark must define highlightColor',
        );
      }
    });
  });

  group('Veloce orange theme', () {
    test('accentColor is Veloce orange (#FF6B00)', () {
      for (final theme in allThemes) {
        expect(
          theme.dark.accentColor,
          VeloceBrand.orange,
          reason: '${theme.name} must use the single Veloce orange accent',
        );
      }
    });

    test('progressRingColor is Veloce orange, progress bg is dark', () {
      for (final theme in allThemes) {
        expect(theme.dark.progressRingColor, VeloceBrand.orange);
      }
    });

    test('background is near-black and surface stays darker than text', () {
      for (final theme in allThemes) {
        expect(
          theme.primaryColor.computeLuminance(),
          lessThan(0.01),
          reason: '${theme.name} primary background must be near-black',
        );
        expect(theme.surfaceColor.computeLuminance(), lessThan(0.02));
        expect(theme.textColor.computeLuminance(), greaterThan(0.8));
      }
    });
  });

  group('ChartPalette', () {
    test('colors list has exactly 7 entries', () {
      expect(ChartPalette.colors, hasLength(7));
    });

    test('byIndex returns valid color for in-range indices', () {
      expect(ChartPalette.byIndex(0), ChartPalette.colors.first);
      expect(ChartPalette.byIndex(6), ChartPalette.colors.last);
    });

    test('byIndex wraps around for out-of-range indices', () {
      expect(ChartPalette.byIndex(7), ChartPalette.colors.first);
      expect(ChartPalette.byIndex(8), ChartPalette.colors[1]);
    });
  });

  group('AppElevation', () {
    const testShadowColor = Color(0x1F000000);

    test('resting returns non-empty list of BoxShadows', () {
      final shadows = AppElevation.resting(testShadowColor);
      expect(shadows, isNotEmpty);
      expect(shadows, hasLength(1));
    });

    test('raised returns non-empty list of BoxShadows', () {
      final shadows = AppElevation.raised(testShadowColor);
      expect(shadows, isNotEmpty);
      expect(shadows, hasLength(2));
    });

    test('floating returns non-empty list of BoxShadows', () {
      final shadows = AppElevation.floating(testShadowColor);
      expect(shadows, isNotEmpty);
      expect(shadows, hasLength(2));
    });

    test('shadow blur radius increases with elevation tier', () {
      final resting = AppElevation.resting(testShadowColor);
      final raised = AppElevation.raised(testShadowColor);
      final floating = AppElevation.floating(testShadowColor);

      expect(floating.first.blurRadius, greaterThan(raised.first.blurRadius));
      expect(raised.first.blurRadius, greaterThan(resting.first.blurRadius));
    });
  });

  group('AppDimensions minTouchTarget', () {
    test('minTouchTarget equals 48.0 (a11y upgrade from 44.0)', () {
      expect(AppDimensions.minTouchTarget, 48.0);
    });
  });
}
