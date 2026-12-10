import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/home_screen.dart';
import 'package:boredom/screens/profile_screen.dart';
import 'package:boredom/services/storage_service.dart';

/// Layout survives the largest text scale Android allows (2.0).
///
/// Overflow in a widget test is reported as an exception, so a null
/// takeException is the proof that nothing was clipped.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
  });

  Future<void> pumpScaled(
    WidgetTester tester,
    Widget child, {
    double scale = 2.0,
  }) async {
    final provider = BoredomProvider();
    await provider.init();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<BoredomProvider>.value(value: provider),
          ChangeNotifierProvider<LanguageProvider>.value(
            value: LanguageProvider.instance,
          ),
          ChangeNotifierProvider<ThemeProvider>.value(
            value: ThemeProvider.instance,
          ),
        ],
        child: MaterialApp(
          builder: (context, appChild) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
            ),
            child: appChild!,
          ),
          home: child,
        ),
      ),
    );
    await tester.pump();
  }

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('Home has no overflow at text scale $scale', (tester) async {
      await pumpScaled(tester, const Scaffold(body: HomeScreen()), scale: scale);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Profile has no overflow at text scale $scale', (tester) async {
      await pumpScaled(
        tester,
        const Scaffold(body: ProfileScreen()),
        scale: scale,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
