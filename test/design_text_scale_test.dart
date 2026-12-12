import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/achievements_screen.dart';
import 'package:boredom/screens/collection_screen.dart';
import 'package:boredom/screens/history_screen.dart';
import 'package:boredom/screens/home_screen.dart';
import 'package:boredom/screens/profile_screen.dart';
import 'package:boredom/screens/stats_screen.dart';
import 'package:boredom/services/storage_service.dart';
import 'package:boredom/widgets/mission_sheet.dart';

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
    Future<void> Function(BoredomProvider)? prepare,
  }) async {
    final provider = BoredomProvider();
    await provider.init();
    if (prepare != null) await prepare(provider);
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
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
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
      await pumpScaled(
        tester,
        const Scaffold(body: HomeScreen()),
        scale: scale,
      );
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

    testWidgets('Stats has no overflow at text scale $scale', (tester) async {
      await pumpScaled(
        tester,
        const Scaffold(body: StatsScreen()),
        scale: scale,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Collection has no overflow at text scale $scale', (
      tester,
    ) async {
      await pumpScaled(
        tester,
        const Scaffold(body: CollectionScreen()),
        scale: scale,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Achievements has no overflow at text scale $scale', (
      tester,
    ) async {
      await pumpScaled(
        tester,
        const Scaffold(body: AchievementsScreen()),
        scale: scale,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('History has no overflow at text scale $scale', (tester) async {
      await pumpScaled(
        tester,
        const Scaffold(body: HistoryScreen()),
        scale: scale,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Mission sheet has no overflow at text scale $scale', (
      tester,
    ) async {
      await pumpScaled(
        tester,
        const Scaffold(body: MissionSheet()),
        scale: scale,
        prepare: (provider) async {
          provider.rollMission();
        },
      );
      expect(tester.takeException(), isNull);
    });
  }
}
