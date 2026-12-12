import 'package:flutter/material.dart';

import '../widgets/kit.dart';

/// App version shown in the Profile footer. Keep in sync with `version:`
/// in pubspec.yaml on every release.
const String kAppVersion = '11.4.0';

/// Semantic color set. Widgets must read these through `context.palette`
/// (never hardcode AppPalette.dark/light) so Dark/Light mode and the
/// accent picker apply everywhere at once.
class AppPalette {
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color accent;

  /// Accent tuned to stay readable as small text on the surfaces. Fills keep
  /// [accent]; only text uses this, because no single accent can pass 4.5:1
  /// on both a black and a white surface.
  final Color accentText;

  /// Label color drawn on top of an [accent] fill.
  final Color onAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color success;
  final Color warning;
  final Color danger;
  final Color emptyBar;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.accent,
    required this.accentText,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.emptyBar,
  });

  /// WCAG relative contrast between two opaque colors.
  static double contrastRatio(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final hi = la > lb ? la : lb;
    final lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }

  /// Nudges [color] toward white or black until it reaches [min] contrast on
  /// [background]. Deterministic and bounded, so palettes stay stable.
  static Color readable(Color color, Color background, {double min = 4.5}) {
    final towardWhite = background.computeLuminance() < 0.5;
    var result = color;
    for (var i = 0; i < 24; i++) {
      if (contrastRatio(result, background) >= min) return result;
      result = Color.lerp(
        result,
        towardWhite ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
        0.08,
      )!;
    }
    return result;
  }

  /// Black or white label for an accent fill, whichever reads better.
  /// Picking the maximum guarantees at least about 4.58:1 for any fill.
  static Color labelOn(Color accent) {
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    return contrastRatio(white, accent) >= contrastRatio(black, accent)
        ? white
        : black;
  }

  static AppPalette dark(Color accent) => AppPalette(
    background: const Color(0xFF101015),
    surface: const Color(0xFF1B1B23),
    surfaceElevated: const Color(0xFF23232F),
    accent: accent,
    // Tuned against the lightest dark surface, which is the worst case.
    accentText: readable(accent, const Color(0xFF23232F)),
    onAccent: labelOn(accent),
    textPrimary: const Color(0xFFF4F4F7),
    textSecondary: const Color(0xFF9B9BA8),
    success: const Color(0xFF57D19C),
    warning: const Color(0xFFE0B457),
    danger: const Color(0xFFE0637A),
    emptyBar: const Color(0xFF2B2B35),
  );

  static AppPalette light(Color accent) {
    // On white the brand accent is often too pale to read as a graphic, so
    // the light theme uses a darkened fill. The hue is kept, only lightness
    // moves, and every value is verified by the contrast test.
    // Tuned against the darkest light surface, which is the worst case.
    const worst = Color(0xFFE7E7EC);
    final fill = readable(accent, worst, min: 3.0);
    return AppPalette(
      background: const Color(0xFFF1F1F4),
      surface: const Color(0xFFFFFFFF),
      surfaceElevated: worst,
      accent: fill,
      accentText: readable(accent, worst),
      onAccent: labelOn(fill),
      textPrimary: const Color(0xFF16161B),
      textSecondary: const Color(0xFF62626E),
      // Darkened from the original pastels: those failed 4.5:1 on the light
      // surfaces, which is exactly what the contrast audit caught.
      success: const Color(0xFF0F6B42),
      warning: const Color(0xFF8A5A00),
      danger: const Color(0xFFB02A45),
      emptyBar: const Color(0xFFDCDCE1),
    );
  }

  /// True black AMOLED surface set. Only the surfaces change; semantic
  /// colors stay identical to [dark] so status colors keep their meaning.
  static AppPalette black(Color accent) => AppPalette(
    background: const Color(0xFF000000),
    surface: const Color(0xFF0D0D11),
    surfaceElevated: const Color(0xFF17171E),
    accent: accent,
    accentText: readable(accent, const Color(0xFF17171E)),
    onAccent: labelOn(accent),

    textPrimary: const Color(0xFFF7F7FA),
    textSecondary: const Color(0xFF9B9BA8),
    success: const Color(0xFF57D19C),
    warning: const Color(0xFFE0B457),
    danger: const Color(0xFFE0637A),
    emptyBar: const Color(0xFF202028),
  );
}

ThemeData buildBoredomTheme({
  required bool light,
  required Color accent,
  bool black = false,
}) {
  final pal = black && !light
      ? AppPalette.black(accent)
      : light
      ? AppPalette.light(accent)
      : AppPalette.dark(accent);
  final base = ThemeData(
    useMaterial3: true,
    brightness: light ? Brightness.light : Brightness.dark,
    colorSchemeSeed: accent,
    scaffoldBackgroundColor: pal.background,
    fontFamily: 'Roboto',
  );

  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: accent,
      surface: pal.surface,
    ),
    textTheme: base.textTheme
        .apply(bodyColor: pal.textPrimary, displayColor: pal.textPrimary)
        .copyWith(
          displayLarge: TextStyle(
            fontSize: AppKit.fsDisplay,
            fontWeight: FontWeight.bold,
            color: pal.textPrimary,
          ),
          headlineMedium: TextStyle(
            fontSize: AppKit.fsHeadline,
            fontWeight: FontWeight.bold,
            color: pal.textPrimary,
          ),
          titleMedium: TextStyle(
            fontSize: AppKit.fsTitle,
            fontWeight: FontWeight.bold,
            color: pal.textPrimary,
          ),
          titleSmall: TextStyle(
            fontSize: AppKit.fsSubtitle,
            fontWeight: FontWeight.w600,
            color: pal.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontSize: AppKit.fsBody,
            color: pal.textPrimary,
          ),
          bodySmall: TextStyle(
            fontSize: AppKit.fsCaption,
            color: pal.textSecondary,
          ),
          labelSmall: TextStyle(
            fontSize: AppKit.fsCaption,
            color: pal.textSecondary,
          ),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: pal.background,
      foregroundColor: pal.textPrimary,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: pal.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: pal.surface,
      indicatorColor: accent.withValues(alpha: 0.25),
      labelTextStyle: WidgetStateProperty.all(
        TextStyle(fontSize: 11, color: pal.textSecondary),
      ),
    ),
  );
}
