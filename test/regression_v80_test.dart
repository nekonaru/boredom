import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/models/mission.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/services/storage_service.dart';
import 'package:boredom/widgets/focus_session.dart';
import 'package:boredom/widgets/plan_block_card.dart';

/// v8.0: focus, plan and the two-mission chooser.
void main() {
  final s = AppStrings('en');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
    await LanguageProvider.instance.setLocale(const Locale('en'));
  });

  Future<BoredomProvider> makeProvider() async {
    final provider = BoredomProvider();
    await provider.init();
    return provider;
  }

  Future<void> pumpWith(
    WidgetTester tester,
    BoredomProvider provider,
    Widget child,
  ) async {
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
        child: MaterialApp(home: Scaffold(body: child)),
      ),
    );
    await tester.pump();
  }

  group('v8.0 plan block', () {
    test('fills the plan deck to three and is idempotent', () async {
      final p = await makeProvider();
      expect(await p.planBlock(), 3);
      expect(p.savedInDeck(BoredomProvider.kPlanDeckId).length, 3);
      expect(await p.planBlock(), 0);
      final ids = p
          .savedInDeck(BoredomProvider.kPlanDeckId)
          .map((m) => m.missionId)
          .toList();
      expect(ids.toSet().length, ids.length);
    });

    test('the plan survives a reload', () async {
      final p = await makeProvider();
      await p.planBlock();
      final fresh = await makeProvider();
      expect(fresh.savedInDeck(BoredomProvider.kPlanDeckId).length, 3);
    });

    testWidgets('the card creates and lists the plan', (tester) async {
      final provider = await makeProvider();
      await pumpWith(tester, provider, const SingleChildScrollView(child: PlanBlockCard()));

      expect(find.text(s.planEmpty), findsOneWidget);
      await tester.tap(find.text(s.planCreate));
      await tester.pumpAndSettle();

      expect(find.text(s.planReady(3)), findsOneWidget);
    });
  });

  group('v8.0 would you rather', () {
    test('offers two distinct short missions', () async {
      final p = await makeProvider();
      final options = p.wouldYouRatherOptions();
      expect(options.length, 2);
      expect(options[0].id, isNot(options[1].id));
      for (final mission in options) {
        expect(mission.maxTime.minutes, lessThanOrEqualTo(15));
      }
    });

    test('the two options are always distinct across every filter combo',
        () async {
      final p = await makeProvider();
      for (final mood in Mood.values) {
        for (final location in LocationType.values) {
          for (final energy in EnergyLevel.values) {
            p.setMood(mood);
            p.setLocation(location);
            p.setEnergy(energy);
            final options = p.wouldYouRatherOptions();
            expect(
              options[0].id,
              isNot(options[1].id),
              reason: 'duplicate for $mood/$location/$energy',
            );
          }
        }
      }
    });

    test('startChosen refuses while a mission is active', () async {
      final p = await makeProvider();
      final mission = p.wouldYouRatherOptions().first;
      expect(p.startChosen(mission), isNotNull);
      expect(p.startChosen(mission), isNull);
      expect(p.currentMission?.mission.id, mission.id);
    });
  });

  group('v8.0 focus session', () {
    testWidgets('counts down and completes the mission', (tester) async {
      final provider = await makeProvider();
      provider.rollMission();
      await pumpWith(
        tester,
        provider,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showFocusSession(context),
            child: const Text('open'),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(s.focusTitle), findsOneWidget);

      await tester.tap(find.text(s.focusStart));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.text(s.focusDone));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(provider.currentMission, isNull);
      expect(provider.history, isNotEmpty);
    });
  });

  group('v8.0 strings', () {
    test('English and Indonesian differ for the new pairs', () {
      final id = AppStrings('id');
      final pairs = <(String, String)>[
        (s.focusTitle, id.focusTitle),
        (s.focusStart, id.focusStart),
        (s.planTitle, id.planTitle),
        (s.planCreate, id.planCreate),
        (s.ratherTitle, id.ratherTitle),
        (s.ratherPick, id.ratherPick),
      ];
      for (final pair in pairs) {
        expect(pair.$1, isNotEmpty);
        expect(pair.$2, isNotEmpty);
        expect(pair.$1, isNot(pair.$2));
      }
    });
  });
}
