import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/models/user_progress.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/achievements_screen.dart';
import 'package:boredom/services/achievement_catalog.dart';
import 'package:boredom/services/mission_catalog.dart';
import 'package:boredom/services/preference_memory.dart';
import 'package:boredom/services/storage_service.dart';
import 'package:boredom/widgets/achievement_badge.dart';

/// v10.0: difficulty feedback, achievement search, bingo signal.
void main() {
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

  group('v10.0 difficulty feedback', () {
    test('the pending rating rides one completion and then clears', () async {
      final p = await makeProvider();
      final mission = MissionCatalog.all.first;
      p.startChosen(mission);
      p.setPendingDifficulty(DifficultyFeedback.tooHard);
      await p.completeMission(MissionOutcome.done);

      expect(p.pendingDifficulty, isNull);
      expect(p.history.last.difficulty, DifficultyFeedback.tooHard);
      expect(PreferenceMemory.tooHardIds(p.history), contains(mission.id));

      // A later better rating wins over the old one.
      p.startChosen(mission);
      p.setPendingDifficulty(DifficultyFeedback.justRight);
      await p.completeMission(MissionOutcome.done);
      expect(
        PreferenceMemory.tooHardIds(p.history),
        isNot(contains(mission.id)),
      );
    });

    test('the rating survives JSON and a backup round trip', () async {
      final p = await makeProvider();
      p.startChosen(MissionCatalog.all.first);
      p.setPendingDifficulty(DifficultyFeedback.tooEasy);
      await p.completeMission(MissionOutcome.done);

      final row = CompletedMission.fromJson(
        jsonDecode(jsonEncode(p.history.last.toJson())) as Map<String, dynamic>,
      );
      expect(row.difficulty, DifficultyFeedback.tooEasy);

      final backup = await p.exportBackup();
      final fresh = await makeProvider();
      expect(await fresh.importBackup(backup), isTrue);
      expect(fresh.history.last.difficulty, DifficultyFeedback.tooEasy);
    });

    test('an old row without the field reads as null', () {
      final row = CompletedMission.fromJson({
        'missionId': 'm',
        'title': 't',
        'emoji': 'e',
        'categoryLabel': 'c',
        'xpEarned': 1,
        'completedAt': DateTime(2026).toIso8601String(),
        'outcome': 'done',
        'mood': null,
      });
      expect(row.difficulty, isNull);
    });

    test('unknown stored values fall back to null', () {
      expect(DifficultyFeedback.parse('weird'), isNull);
      expect(DifficultyFeedback.parse(null), isNull);
      expect(DifficultyFeedback.parse('tooHard'), DifficultyFeedback.tooHard);
    });
  });

  group('v10.0 bingo signal', () {
    test('defaults false and clears', () async {
      final p = await makeProvider();
      expect(p.lastBingoLine, isFalse);
      p.lastBingoLine = true;
      p.clearLastBingoLine();
      expect(p.lastBingoLine, isFalse);
    });
  });

  group('v10.0 achievement search', () {
    testWidgets('filters the grid by title', (tester) async {
      // Tall surface so the lazy grid actually builds its cards.
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final provider = await makeProvider();
      // Locked badges hide their title behind a mask by design, so unlock
      // one first and search for that real title.
      provider.startChosen(MissionCatalog.all.first);
      await provider.completeMission(MissionOutcome.done);
      final unlocked = AchievementCatalog.all.firstWhere(
        (a) => provider.unlockedAchievementIds.contains(a.id),
      );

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
          child: const MaterialApp(home: Scaffold(body: AchievementsScreen())),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField), unlocked.title);
      await tester.pump();

      // Exactly one badge matches the title.
      expect(find.byType(AchievementBadge), findsOneWidget);
      expect(find.text(unlocked.title), findsWidgets);
    });
  });
}
