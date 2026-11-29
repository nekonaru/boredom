import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/models/saved_mission.dart';
import 'package:boredom/models/user_progress.dart';
import 'package:boredom/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
  });

  group('v5.2.2 reroll tokens', () {
    test('defaults to zero for a fresh and a legacy save', () {
      expect(const UserProgress().rerollTokens, 0);
      expect(UserProgress.fromJson({'totalXp': 10}).rerollTokens, 0);
    });

    test('round trips through JSON and copyWith', () {
      final progress = UserProgress(totalXp: 75, rerollTokens: 3);
      final json = progress.toJson();
      expect(json['rerollTokens'], 3);

      final restored = UserProgress.fromJson(json);
      expect(restored.rerollTokens, 3);
      expect(restored.totalXp, 75);

      expect(restored.copyWith(rerollTokens: 5).rerollTokens, 5);
      expect(restored.copyWith().rerollTokens, 3);
    });
  });

  group('v5.2.2 completed mission mood', () {
    CompletedMission row({String? mood}) => CompletedMission(
          missionId: 'm1',
          title: 'Walk',
          emoji: 'leaf',
          categoryLabel: 'Outdoor',
          xpEarned: 20,
          completedAt: DateTime(2026, 11, 29, 9),
          mood: mood,
        );

    test('defaults to null for a fresh and a legacy row', () {
      expect(row().mood, isNull);
      expect(
        CompletedMission.fromJson({
          'missionId': 'm1',
          'title': 'Walk',
          'emoji': 'leaf',
          'categoryLabel': 'Outdoor',
          'xpEarned': 20,
          'completedAt': '2026-11-29T09:00:00.000',
        }).mood,
        isNull,
      );
    });

    test('round trips a set mood through JSON', () {
      final restored = CompletedMission.fromJson(row(mood: 'bored').toJson());
      expect(restored.mood, 'bored');
      expect(restored.missionId, 'm1');
    });
  });

  group('v5.2.2 deck substrate', () {
    test('old saved JSON parses with General deck defaults', () {
      final old = SavedMission.fromJson({
        'missionId': 'home_01',
        'savedAt': '2026-11-29T09:00:00.000',
      });
      expect(old.deckId, '');
      expect(old.order, 0);
    });

    test('new fields persist through storage JSON', () async {
      final entry = SavedMission(
        missionId: 'code_02',
        savedAt: DateTime(2026, 11, 29, 10),
        deckId: 'focus',
        order: 4,
      );

      final json = entry.toJson();
      expect(json['deckId'], 'focus');
      expect(json['order'], 4);

      await StorageService.instance.saveSavedMissions([entry]);
      final loaded = await StorageService.instance.loadSavedMissions();
      expect(loaded.single.deckId, 'focus');
      expect(loaded.single.order, 4);
      expect(loaded.single.missionId, 'code_02');
    });
  });

  group('v5.2.2 strings', () {
    // Every getter added in this release, with sample arguments where the
    // getter is parameterized.
    List<String> values(AppStrings s) => [
          s.deckTitle,
          s.deckGeneral,
          s.deckCreate,
          s.deckRename,
          s.deckDelete,
          s.deckAssign,
          s.deckRoll,
          s.deckEmpty,
          s.deckSavedCount(2),
          s.rerollTokenTitle,
          s.rerollTokenDesc,
          s.rerollTokenBalance(2),
          s.difficultyTitle,
          s.difficultyDesc,
          s.difficultyLabel(2),
          s.moodCheckinTitle,
          s.moodCheckinDesc,
          s.packTitle,
          s.packEmpty,
          s.packFilterLabel,
        ];

    test('every new getter is non-empty in both languages', () {
      for (final code in ['en', 'id']) {
        for (final value in values(AppStrings(code))) {
          expect(value, isNotEmpty, reason: '$code returned an empty string');
        }
      }
    });

    test('English and Indonesian differ for the new pairs', () {
      final en = values(const AppStrings('en'));
      final id = values(const AppStrings('id'));
      for (var i = 0; i < en.length; i++) {
        expect(en[i], isNot(id[i]), reason: 'pair $i is identical');
      }
    });

    test('previous localization holes are translated', () {
      const en = AppStrings('en');
      const id = AppStrings('id');
      expect(id.brand, isNotEmpty);
      expect(en.missionNo(1), isNot(id.missionNo(1)));
      expect(en.rerollBtn(1), isNot(id.rerollBtn(1)));
      expect(en.chainsTitle, isNot(id.chainsTitle));
      expect(en.mTotalXp, isNot(id.mTotalXp));
      expect(en.versionFooter('5.2.2'), isNot(id.versionFooter('5.2.2')));
      // The corrupted Arabic token is gone; the ID value is plain Indonesian.
      expect(id.insightsTitle, 'Apa kata datamu');
      expect(id.insightsTitle.contains('\u064A\u0642\u0648\u0644'), isFalse);
    });
  });
}
