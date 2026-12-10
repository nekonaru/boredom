import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/boredom_provider.dart';
import 'providers/language_provider.dart';
import 'providers/theme_provider.dart';
import 'l10n/app_strings.dart';
import 'services/day_clock.dart';
import 'screens/onboarding_screen.dart';
import 'screens/root_shell.dart';
import 'utils/app_theme.dart';
import 'widgets/kit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Everything is loaded here, once, and awaited before the first frame:
  // calling load() from build() re-ran it on every rebuild and could race a
  // user's language or theme change, snapping the selection back to the
  // previously persisted value. Awaiting all three also removes the startup
  // flicker where the app painted in the default language or theme first.
  final boredom = BoredomProvider();
  await Future.wait([
    LanguageProvider.instance.load(),
    ThemeProvider.instance.load(),
    boredom.init(),
  ]);
  // One midnight timer and one resume observer for the whole app.
  DayClock.instance.start();
  runApp(BoredomApp(boredom: boredom));
}

class BoredomApp extends StatelessWidget {
  /// A provider already initialized by [main]. Tests render the app without
  /// it and let the in-tree provider load itself behind the startup gate.
  final BoredomProvider? boredom;

  const BoredomApp({super.key, this.boredom});

  @override
  Widget build(BuildContext context) {
    final ready = boredom;
    return MultiProvider(
      providers: [
        if (ready != null)
          ChangeNotifierProvider.value(value: ready)
        else
          ChangeNotifierProvider(create: (_) => BoredomProvider()..init()),
        ChangeNotifierProvider.value(value: LanguageProvider.instance),
        ChangeNotifierProvider.value(value: ThemeProvider.instance),
      ],
      child: Consumer2<LanguageProvider, ThemeProvider>(
        builder: (context, lang, tp, _) => MaterialApp(
          title: 'Boredom',
          // Lets Android restore the shell state after process death.
          restorationScopeId: 'boredom',
          debugShowCheckedModeBanner: false,
          theme: buildBoredomTheme(light: true, accent: tp.accent),
          darkTheme: buildBoredomTheme(
            light: false,
            accent: tp.accent,
            black: tp.themeMode == ThemeModeKind.black,
          ),
          themeMode: tp.materialThemeMode,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final light = tp.isEffectivelyLight(media.platformBrightness);
            final pal = tp.paletteFor(media.platformBrightness);
            // Respect the system font size AND the in-app choice instead of
            // replacing one with the other. Clamped so a huge system scale
            // cannot break the layout past what the app supports.
            final effectiveScale = AppKit.effectiveTextScale(
              media.textScaler.scale(1.0),
              tp.fontScale,
            );
            // Status and navigation bar icons follow the theme, so they stay
            // readable on light, dark and true black surfaces.
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: light
                    ? Brightness.dark
                    : Brightness.light,
                systemNavigationBarColor: pal.background,
                systemNavigationBarIconBrightness: light
                    ? Brightness.dark
                    : Brightness.light,
              ),
              child: MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(effectiveScale),
                  disableAnimations: media.disableAnimations || tp.reduceMotion,
                ),
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          locale: lang.locale,
          // Without these the time picker, date picker and text selection
          // toolbar stay English inside an otherwise Indonesian app.
          supportedLocales: const [Locale('en'), Locale('id')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const _AppGate(),
        ),
      ),
    );
  }
}

/// Waits for local progress to load before rendering the main UI,
/// so there is no "level 1, 0 XP" flicker for a split second on launch.
class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    final loaded = context.select<BoredomProvider, bool>((p) => p.loaded);
    final error = context.select<BoredomProvider, String?>((p) => p.loadError);
    if (!loaded) {
      final pal = context.palette;
      return Scaffold(
        backgroundColor: pal.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppKit.skeleton(context, width: 180, height: 24),
              const SizedBox(height: 16),
              AppKit.skeleton(context, width: 240, height: 12),
              const SizedBox(height: 8),
              AppKit.skeleton(context, width: 200, height: 12),
            ],
          ),
        ),
      );
    }
    if (error != null) return _LoadFailedScreen(message: error);
    final seenOnboarding = context.select<BoredomProvider, bool>(
      (p) => p.onboardingDone,
    );
    if (!seenOnboarding) return const OnboardingScreen();
    return const RootShell();
  }
}

/// Shown when local data could not be read at startup. Previously this
/// state was an endless spinner with no way out.
class _LoadFailedScreen extends StatelessWidget {
  final String message;
  const _LoadFailedScreen({required this.message});

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final s = context.str;
    return Scaffold(
      backgroundColor: pal.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('😵', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 16),
                Text(
                  s.loadFailedTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: pal.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.loadFailedDesc,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: pal.textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => context.read<BoredomProvider>().retryLoad(),
                  child: Text(s.tryAgain),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
