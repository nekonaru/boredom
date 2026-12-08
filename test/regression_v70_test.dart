import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/models/mission.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/home_screen.dart';
import 'package:boredom/services/storage_service.dart';

/// v7.0: the 60-second first minute and progressive Home.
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

  Future<void> pumpHome(WidgetTester tester, BoredomProvider provider) async {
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
        child: const MaterialApp(home: Scaffold(body: HomeScreen())),
      ),
    );
    await tester.pump();
  }

  group('v7.0 micro action', () {
    test('starts one short mission and refuses a second', () async {
      final p = await makeProvider();
      final mission = p.startMicroAction(Mood.curious);
      expect(mission, isNotNull);
      expect(mission!.maxTime.minutes, lessThanOrEqualTo(5));
      expect(p.currentMission, isNotNull);
      expect(p.startMicroAction(Mood.lazy), isNull);
    });

    test('does not rewrite the saved filter selection', () async {
      final p = await makeProvider();
      final mood = p.selectedMood;
      final time = p.selectedTime;
      p.startMicroAction(Mood.energetic);
      expect(p.selectedMood, mood);
      expect(p.selectedTime, time);
    });

    test('restoreMoodMarker puts the saved filter mood back', () async {
      final p = await makeProvider();
      final saved = p.selectedMood;
      p.startMicroAction(Mood.curious);
      expect(p.moodBeforeRoll, Mood.curious.name);
      p.restoreMoodMarker();
      expect(p.moodBeforeRoll, saved.name);
    });

    test('isNewUser flips at the disclosure threshold', () async {
      final p = await makeProvider();
      expect(p.isNewUser, isTrue);
      p.progress = p.progress.copyWith(
        totalMissionsCompleted: BoredomProvider.kAdvancedHomeAfter,
      );
      expect(p.isNewUser, isFalse);
    });
  });

  group('v7.0 home', () {
    testWidgets('a new user sees the hero and not the advanced sections',
        (tester) async {
      final provider = await makeProvider();
      await pumpHome(tester, provider);

      expect(find.text(s.microHeroTitle), findsOneWidget);
      expect(find.text(s.weeklyChallengeTitle), findsNothing);
      expect(find.text(s.bingoTitle), findsNothing);

      await tester.ensureVisible(find.text(s.microMore));
      await tester.pumpAndSettle();
      await tester.tap(find.text(s.microMore));
      await tester.pumpAndSettle();
      expect(find.text(s.weeklyChallengeTitle), findsOneWidget);
    });

    testWidgets('the hero runs one short mission to a completion',
        (tester) async {
      final provider = await makeProvider();
      await pumpHome(tester, provider);

      await tester.tap(find.text(s.microHeroButton));
      await tester.pumpAndSettle();
      expect(find.text(s.microCheckinTitle), findsOneWidget);

      await tester.tap(find.text(s.microCheckinTired));
      await tester.pumpAndSettle();
      expect(provider.currentMission, isNotNull);

      final before = provider.history.length;
      await tester.tap(find.text(s.microDone));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(provider.currentMission, isNull);
      expect(provider.history.length, before + 1);
    });
  });
}
