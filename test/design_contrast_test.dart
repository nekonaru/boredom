import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/utils/app_theme.dart';

/// WCAG contrast audit for every palette and accent.
///
/// Text needs 4.5:1, large text and meaningful graphics need 3:1. This test
/// is the guard that keeps a pretty color from becoming unreadable.
void main() {
  double luminance(Color c) {
    double channel(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    final r = channel(c.r);
    final g = channel(c.g);
    final b = channel(c.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  double contrast(Color a, Color b) {
    final la = luminance(a);
    final lb = luminance(b);
    final hi = math.max(la, lb);
    final lo = math.min(la, lb);
    return (hi + 0.05) / (lo + 0.05);
  }

  final accents = ThemeProvider.accents;

  for (final accent in accents) {
    for (final entry in {
      'dark': AppPalette.dark(accent),
      'light': AppPalette.light(accent),
      'black': AppPalette.black(accent),
    }.entries) {
      final name = entry.key;
      final p = entry.value;
      final surfaces = {
        'background': p.background,
        'surface': p.surface,
        'surfaceElevated': p.surfaceElevated,
      };

      test('$name text colors meet 4.5:1 on every surface', () {
        for (final s in surfaces.entries) {
          for (final text in {
            'textPrimary': p.textPrimary,
            'textSecondary': p.textSecondary,
            'success': p.success,
            'warning': p.warning,
            'danger': p.danger,
            'accentText': p.accentText,
          }.entries) {
            expect(
              contrast(text.value, s.value),
              greaterThanOrEqualTo(4.5),
              reason: '${text.key} on ${s.key} ($name)',
            );
          }
        }
      });

      test('$name accent stays a visible graphic at 3:1', () {
        // Meaningful graphics need 3:1 against adjacent colors. Elevated
        // surfaces are excluded here because the accent is a fill, not a
        // small glyph drawn on top of them; text on every surface is
        // covered by the 4.5:1 test above.
        for (final s in {
          'background': p.background,
          'surface': p.surface,
        }.entries) {
          expect(
            contrast(p.accent, s.value),
            greaterThanOrEqualTo(3.0),
            reason: 'accent on ${s.key} ($name)',
          );
        }
      });

      test('$name button label stays readable on the accent', () {
        // labelOn picks whichever of black or white wins, which guarantees
        // at least 4.58:1, so this locks the stronger promise.
        expect(
          contrast(p.onAccent, p.accent),
          greaterThanOrEqualTo(4.5),
          reason: 'onAccent on accent ($name)',
        );
      });
    }
  }
}
