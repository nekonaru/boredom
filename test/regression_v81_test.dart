import 'package:flutter_test/flutter_test.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/models/journal_entry.dart';
import 'package:boredom/models/user_progress.dart';
import 'package:boredom/services/daily_prompt_catalog.dart';
import 'package:boredom/services/memory_service.dart';

/// v8.1: memory and meaning derived from the record.
void main() {
  final s = AppStrings('en');
  final now = DateTime(2026, 12, 10, 15);

  CompletedMission row(
    String id, {
    required DateTime at,
    String category = 'creative',
    MissionOutcome? outcome,
  }) =>
      CompletedMission(
        missionId: id,
        title: id,
        emoji: '🎯',
        categoryLabel: category,
        xpEarned: 10,
        completedAt: at,
        outcome: outcome,
      );

  JournalEntry note(String missionId, JournalMood mood) => JournalEntry(
        missionId: missionId,
        note: 'n',
        mood: mood,
        writtenAt: now,
      );

  group('v8.1 on this day', () {
    test('groups only the exact milestone days', () {
      final hits = MemoryService.onThisDay([
        row('a', at: DateTime(2026, 12, 3, 9)), // 7 days
        row('b', at: DateTime(2026, 12, 3, 21)),
        row('c', at: DateTime(2026, 11, 10)), // 30 days
        row('d', at: DateTime(2025, 12, 10)), // 365 days
        row('e', at: DateTime(2026, 12, 9)), // yesterday, not a milestone
      ], now);
      expect(hits.map((h) => h.daysAgo).toList(), [7, 30, 365]);
      expect(hits.first.entries.length, 2);
    });

    test('is empty when nothing matches', () {
      expect(
        MemoryService.onThisDay([row('a', at: DateTime(2026, 12, 9))], now),
        isEmpty,
      );
    });
  });

  group('v8.1 mood insight', () {
    test('needs at least two great moods in one category', () {
      final history = [
        row('a', at: now),
        row('b', at: now),
        row('c', at: now),
      ];
      expect(
        MemoryService.bestCategory(history, [note('a', JournalMood.great)]),
        isNull,
      );
      expect(
        MemoryService.bestCategory(history, [
          note('a', JournalMood.great),
          note('b', JournalMood.great),
          note('c', JournalMood.meh),
        ]),
        'creative',
      );
    });
  });

  group('v8.1 personal bests', () {
    test('busiest day and best hour need real evidence', () {
      expect(MemoryService.busiestDay([]), isNull);
      expect(MemoryService.bestHour([]), isNull);

      final history = [
        for (var i = 0; i < 6; i++)
          row('m$i', at: DateTime(2026, 12, 2, 9, i)),
        row('x', at: DateTime(2026, 12, 3)),
      ];
      expect(MemoryService.busiestDay(history), DateTime(2026, 12, 2));
      expect(MemoryService.bestHour(history), 9);

      // A flat spread is not a peak.
      final flat = [
        row('a', at: DateTime(2026, 12, 2, 9)),
        row('b', at: DateTime(2026, 12, 2, 10)),
        row('c', at: DateTime(2026, 12, 2, 11)),
        row('d', at: DateTime(2026, 12, 2, 12)),
        row('e', at: DateTime(2026, 12, 2, 13)),
      ];
      expect(MemoryService.bestHour(flat), isNull);
    });
  });

  group('v8.1 daily prompt', () {
    test('is stable per day and rotates', () {
      final a = DailyPromptCatalog.forDate(DateTime(2026, 12, 10, 1));
      final b = DailyPromptCatalog.forDate(DateTime(2026, 12, 10, 23));
      final c = DailyPromptCatalog.forDate(DateTime(2026, 12, 11));
      expect(a.id, b.id);
      expect(a.id, isNot(c.id));
    });

    test('every prompt is complete in both languages', () {
      expect(DailyPromptCatalog.all.length, greaterThanOrEqualTo(10));
      for (final prompt in DailyPromptCatalog.all) {
        expect(prompt.text, isNotEmpty);
        expect(prompt.textId, isNotEmpty);
        expect(prompt.text, isNot(prompt.textId));
      }
      final ids = DailyPromptCatalog.all.map((p) => p.id).toSet();
      expect(ids.length, DailyPromptCatalog.all.length);
    });
  });

  group('v8.1 strings', () {
    test('English and Indonesian differ', () {
      final id = AppStrings('id');
      expect(s.onThisDayTitle, isNot(id.onThisDayTitle));
      expect(s.memoryAgo(7), isNot(id.memoryAgo(7)));
      expect(s.memoryAgo(365), isNot(id.memoryAgo(365)));
      expect(s.wrappedTitle, isNot(id.wrappedTitle));
      expect(s.wrappedText(3, 'x', 'y'), isNot(id.wrappedText(3, 'x', 'y')));
    });
  });
}
