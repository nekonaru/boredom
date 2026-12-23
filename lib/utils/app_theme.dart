import 'package:flutter/material.dart';

import '../widgets/kit.dart';

/// App version shown in the Profile footer. Keep in sync with `version:`
/// in pubspec.yaml on every release.
const String kAppVersion = '12.0.0';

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

  /// 1px separator for cards and rows. Tinted from the ink, not from a raw
  /// white, so it stays visible on paper in light mode.
  final Color hairline;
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
    required this.hairline,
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
    background: const Color(0xFF0F0E13),
    surface: const Color(0xFF191821),
    surfaceElevated: const Color(0xFF232030),
    accent: accent,
    // Tuned against the lightest dark surface, which is the worst case.
    accentText: readable(accent, const Color(0xFF232030)),
    onAccent: labelOn(accent),
    textPrimary: const Color(0xFFF5F2EC),
    textSecondary: const Color(0xFFA6A2B0),
    hairline: const Color(0xFFFFFFFF).withValues(alpha: 0.08),
    success: const Color(0xFF5BD6A2),
    warning: const Color(0xFFE5BA63),
    danger: const Color(0xFFE5687F),
    emptyBar: const Color(0xFF2B2935),
  );

  static AppPalette light(Color accent) {
    // On paper the brand accent is often too pale to read as a graphic, so
    // the light theme uses a darkened fill. The hue is kept, only lightness
    // moves, and every value is verified by the contrast test.
    // Tuned against the darkest light surface, which is the worst case.
    const worst = Color(0xFFEDE6DA);
    final fill = readable(accent, worst, min: 3.0);
    return AppPalette(
      background: const Color(0xFFF4F0E7),
      surface: const Color(0xFFFFFFFF),
      surfaceElevated: worst,
      accent: fill,
      accentText: readable(accent, worst),
      onAccent: labelOn(fill),
      textPrimary: const Color(0xFF17161B),
      textSecondary: const Color(0xFF5C574E),
      hairline: const Color(0xFF17161B).withValues(alpha: 0.10),
      // Darkened from the original pastels: those failed 4.5:1 on the light
      // surfaces, which is exactly what the contrast audit caught.
      success: const Color(0xFF0F6B42),
      warning: const Color(0xFF8A5A00),
      danger: const Color(0xFFB02A45),
      emptyBar: const Color(0xFFDED8CC),
    );
  }

  /// True black AMOLED surface set. Only the surfaces change; semantic
  /// colors stay identical to [dark] so status colors keep their meaning.
  static AppPalette black(Color accent) => AppPalette(
    background: const Color(0xFF000000),
    surface: const Color(0xFF0C0B10),
    surfaceElevated: const Color(0xFF16141C),
    accent: accent,
    accentText: readable(accent, const Color(0xFF16141C)),
    onAccent: labelOn(accent),
    textPrimary: const Color(0xFFF7F5F0),
    textSecondary: const Color(0xFFA6A2B0),
    hairline: const Color(0xFFFFFFFF).withValues(alpha: 0.09),
    success: const Color(0xFF5BD6A2),
    warning: const Color(0xFFE5BA63),
    danger: const Color(0xFFE5687F),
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
  final brightness = light ? Brightness.light : Brightness.dark;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorSchemeSeed: accent,
    scaffoldBackgroundColor: pal.background,
    fontFamily: 'Roboto',
    // The native Android spark instead of a ripple that reads as generic.
    splashFactory: InkSparkle.splashFactory,
  );

  // Display text: the bundled serif with size-matched optical sizing. Defined
  // once here so every headline in the theme shares the exact same recipe.
  TextStyle display(
    double size, {
    FontWeight weight = FontWeight.w600,
    double spacing = -0.6,
    double height = 1.08,
  }) => TextStyle(
    fontFamily: AppKit.fontDisplay,
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: spacing,
    fontVariations: [
      FontVariation('wght', weight.value.toDouble()),
      FontVariation('opsz', size),
    ],
  );

  final scheme = base.colorScheme.copyWith(
    primary: pal.accent,
    onPrimary: pal.onAccent,
    primaryContainer: pal.accent.withValues(alpha: 0.18),
    onPrimaryContainer: pal.accentText,
    secondary: pal.accent,
    onSecondary: pal.onAccent,
    surface: pal.surface,
    onSurface: pal.textPrimary,
    surfaceContainerHighest: pal.surfaceElevated,
    onSurfaceVariant: pal.textSecondary,
    outline: pal.textSecondary.withValues(alpha: 0.4),
    outlineVariant: pal.hairline,
    error: pal.danger,
  );

  final pill = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppKit.rPill),
  );

  return base.copyWith(
    colorScheme: scheme,
    textTheme: base.textTheme
        .apply(bodyColor: pal.textPrimary, displayColor: pal.textPrimary)
        .copyWith(
          displayLarge: display(AppKit.fsHero, height: 1.0, spacing: -1.2),
          displayMedium: display(AppKit.fsDisplay, spacing: -0.9),
          displaySmall: display(AppKit.fsHeadline, spacing: -0.7),
          headlineMedium: display(AppKit.fsHeadline, spacing: -0.7),
          headlineSmall: display(AppKit.fsTitle, spacing: -0.3),
          titleLarge: display(AppKit.fsSubtitle, weight: FontWeight.w600),
          titleMedium: TextStyle(
            fontSize: AppKit.fsTitle,
            fontWeight: FontWeight.w700,
            color: pal.textPrimary,
          ),
          titleSmall: TextStyle(
            fontSize: AppKit.fsSubtitle,
            fontWeight: FontWeight.w600,
            color: pal.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: AppKit.fsSubtitle,
            color: pal.textPrimary,
            height: 1.45,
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
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: pal.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: pal.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: display(AppKit.fsTitle, spacing: -0.3),
    ),
    cardTheme: CardThemeData(
      color: pal.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppKit.rLg),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: pal.accent,
        foregroundColor: pal.onAccent,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
        shape: pill,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: pal.accent,
        foregroundColor: pal.onAccent,
        shape: pill,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: pal.accentText,
        side: BorderSide(color: pal.accentText.withValues(alpha: 0.45)),
        shape: pill,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: pal.accentText,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: pal.surface,
      selectedColor: pal.accent,
      labelStyle: TextStyle(
        color: pal.textSecondary,
        fontWeight: FontWeight.w600,
        fontSize: AppKit.fsBody,
      ),
      secondaryLabelStyle: TextStyle(
        color: pal.onAccent,
        fontWeight: FontWeight.w600,
        fontSize: AppKit.fsBody,
      ),
      side: BorderSide(color: pal.textSecondary.withValues(alpha: 0.22)),
      shape: const StadiumBorder(),
      showCheckmark: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: pal.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: pal.accent.withValues(alpha: 0.25),
      labelTextStyle: WidgetStateProperty.all(
        TextStyle(fontSize: 11, color: pal.textSecondary),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: pal.surfaceElevated,
      contentTextStyle: TextStyle(
        color: pal.textPrimary,
        fontSize: AppKit.fsBody,
      ),
      actionTextColor: pal.accentText,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppKit.rMd),
      ),
      insetPadding: const EdgeInsets.fromLTRB(
        AppKit.lg,
        0,
        AppKit.lg,
        AppKit.lg,
      ),
      elevation: 6,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: pal.surfaceElevated,
      modalBackgroundColor: pal.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppKit.rXl)),
      ),
      dragHandleColor: pal.textSecondary.withValues(alpha: 0.35),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: pal.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppKit.rXl),
      ),
      titleTextStyle: display(AppKit.fsTitle, spacing: -0.3),
      contentTextStyle: TextStyle(
        color: pal.textSecondary,
        fontSize: AppKit.fsBody,
        height: 1.5,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: pal.accent,
      linearTrackColor: pal.emptyBar,
      circularTrackColor: pal.emptyBar,
      linearMinHeight: 6,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? pal.onAccent
            : pal.textSecondary,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? pal.accent : pal.emptyBar,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    dividerTheme: DividerThemeData(color: pal.hairline, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: pal.surface,
      hintStyle: TextStyle(color: pal.textSecondary, fontSize: AppKit.fsBody),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppKit.md + 2,
        vertical: AppKit.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppKit.rMd),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppKit.rMd),
        borderSide: BorderSide(color: pal.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppKit.rMd),
        borderSide: BorderSide(color: pal.accent, width: 1.4),
      ),
      prefixIconColor: pal.textSecondary,
      suffixIconColor: pal.textSecondary,
    ),
    iconTheme: IconThemeData(color: pal.textSecondary, size: 22),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: pal.accent,
      selectionColor: pal.accent.withValues(alpha: 0.28),
      selectionHandleColor: pal.accent,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: pal.surfaceElevated,
        borderRadius: BorderRadius.circular(AppKit.rSm),
        border: Border.all(color: pal.hairline),
      ),
      textStyle: TextStyle(color: pal.textPrimary, fontSize: AppKit.fsCaption),
      waitDuration: const Duration(milliseconds: 400),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
      },
    ),
  );
}
