import 'package:flutter_test/flutter_test.dart';

import 'package:boredom/models/user_progress.dart';
import 'package:boredom/services/bingo.dart';
import 'package:boredom/services/category_mastery.dart';
import 'package:boredom/services/csv_export.dart';
import 'package:boredom/services/daily_ritual.dart';
import 'package:boredom/services/history_calendar.dart';
import 'package:boredom/services/weekly_challenge.dart';

CompletedMission entry({
  String id = 'm1',
  String title = 'Drink water',
  String category = 'Learning',
  int xp = 15,
  required DateTime at,
  MissionOutcome? outcome,
}) {
  return CompletedMission(
    missionId: id,
    title: title,
    emoji: 'X',
    categoryLabel: category,
    xpEarned: xp,
    completedAt: at,
    outcome: outcome,
  );
}

BingoCard markAll(BingoCard card, List<int> indexes) {
  var result = card;
  for (final index in indexes) {
    result = markCategory(result, result.cells[index].category);
  }
  return result;
}

void main() {
  group('v5.3.1 daily ritual', () {
    test('same calendar day grants the bonus regardless of hour', () {
      final progress = UserProgress(
        lastCompletedDate: DateTime(2026, 1, 5, 23, 59),
      );
      expect(DailyRitual.firstMissionDoneToday(progress, DateTime(2026, 1, 5, 8)), isTrue);
      expect(DailyRitual.firstMissionDoneToday(progress, DateTime(2026, 1, 5, 23, 59, 59)), isTrue);
      expect(DailyRitual.bonusXpFor(progress, DateTime(2026, 1, 5, 8)), 10);
      expect(DailyRitual.bonusXp, 10);
    });

    test('day rollover resets the ritual and a future date does not count', () {
      final progress = UserProgress(
        lastCompletedDate: DateTime(2026, 1, 5, 23, 59),
      );
      expect(DailyRitual.firstMissionDoneToday(progress, DateTime(2026, 1, 6, 0, 1)), isFalse);
      expect(DailyRitual.bonusXpFor(progress, DateTime(2026, 1, 6, 0, 1)), 0);

      final future = UserProgress(
        lastCompletedDate: DateTime(2026, 1, 7, 7),
      );
      expect(DailyRitual.firstMissionDoneToday(future, DateTime(2026, 1, 6)), isFalse);
    });

    test('missing completion date is pending and progress is untouched', () {
      final progress = UserProgress(totalXp: 42);
      final before = progress.lastCompletedDate;
      expect(DailyRitual.firstMissionDoneToday(progress, DateTime(2026, 1, 6)), isFalse);
      expect(DailyRitual.bonusXpFor(progress, DateTime(2026, 1, 6)), 0);
      expect(progress.totalXp, 42);
      expect(identical(progress.lastCompletedDate, before), isTrue);
    });
  });

  group('v5.3.1 bingo', () {
    test('weekStart returns Monday midnight for any day in the week', () {
      expect(weekStart(DateTime(2026, 1, 7, 23, 59)), DateTime(2026, 1, 5));
      expect(weekStart(DateTime(2026, 1, 5, 0, 0)), DateTime(2026, 1, 5));
      expect(weekStart(DateTime(2026, 1, 11)), DateTime(2026, 1, 5));
    });

    test('card is deterministic per week and rotates across weeks', () {
      final monday = BingoCard.initial(DateTime(2026, 1, 5));
      final sameWeek = BingoCard.initial(DateTime(2026, 1, 10));
      final nextWeek = BingoCard.initial(DateTime(2026, 1, 12));

      expect(monday.cells.length, 9);
      expect(monday.cells.map((c) => c.category).toSet(), bingoCategorySeed.toSet());
      expect(monday.cells.every((c) => !c.marked), isTrue);
      expect(monday.weekStart, DateTime(2026, 1, 5));
      expect(
        sameWeek.cells.map((c) => c.category).toList(),
        monday.cells.map((c) => c.category).toList(),
      );
      expect(
        nextWeek.cells.map((c) => c.category).toList(),
        isNot(monday.cells.map((c) => c.category).toList()),
      );
    });

    test('marking returns a new card and leaves the original unchanged', () {
      final card = BingoCard.initial(DateTime(2026, 1, 5));
      final category = card.cells[0].category;
      final marked = markCategory(card, category.toUpperCase());

      expect(identical(marked, card), isFalse);
      expect(card.cells[0].marked, isFalse);
      expect(marked.cells[0].marked, isTrue);
      expect(marked.cells[1].marked, isFalse);
      expect(marked.completedLines, 0);

      final again = markCategory(marked, category);
      expect(identical(again, marked), isTrue);
      expect(
        markCategory(card, 'Not A Category').cells.map((c) => c.marked),
        card.cells.map((c) => c.marked),
      );
      expect(card.mark(category).cells[0].marked, isTrue);
    });

    test('rows, columns and diagonals each count one line', () {
      final card = BingoCard.initial(DateTime(2026, 1, 5));
      expect(markAll(card, [0, 1, 2]).completedLines, 1);
      expect(markAll(card, [0, 3, 6]).completedLines, 1);
      expect(markAll(card, [0, 4, 8]).completedLines, 1);
      expect(markAll(card, [2, 4, 6]).completedLines, 1);
      expect(markAll(card, [0, 1, 2, 3, 4, 5, 6, 7, 8]).completedLines, 8);
      expect(markAll(card, [0, 1, 2, 3, 4, 5, 6, 7, 8]).isComplete, isTrue);
    });
  });

  group('v5.3.1 weekly challenge', () {
    test('ISO week numbers cross year boundaries correctly', () {
      expect(WeeklyChallenge.weekNumber(DateTime(2026, 1, 1)), 1);
      expect(WeeklyChallenge.weekNumber(DateTime(2025, 12, 29)), 1);
      expect(WeeklyChallenge.weekNumber(DateTime(2026, 12, 31)), 53);
      expect(WeeklyChallenge.weekNumber(DateTime(2021, 1, 1)), 53);
      expect(WeeklyChallenge.weekNumber(DateTime(2024, 1, 1)), 1);
    });

    test('catalog has three complete challenges with valid rewards', () {
      expect(WeeklyChallenge.all.length, 3);
      expect(WeeklyChallenge.all.map((c) => c.id).toSet().length, 3);
      for (final challenge in WeeklyChallenge.all) {
        expect(challenge.title.isNotEmpty, isTrue);
        expect(challenge.titleId.isNotEmpty, isTrue);
        expect(challenge.emoji.isNotEmpty, isTrue);
        expect(challenge.rewardXp, inInclusiveRange(150, 250));
        expect(challenge.category.isNotEmpty, isTrue);
      }
    });

    test('forDate is stable inside a week and rotates by week number', () {
      final monday = DateTime(2026, 1, 5);
      final sameWeek = WeeklyChallenge.forDate(monday.add(const Duration(days: 6)));
      expect(sameWeek.id, WeeklyChallenge.forDate(monday).id);

      final ids = <String>[];
      for (var week = 0; week < 6; week++) {
        final date = monday.add(Duration(days: 7 * week));
        final expected = WeeklyChallenge.all[
            WeeklyChallenge.weekNumber(date) % WeeklyChallenge.all.length];
        expect(WeeklyChallenge.forDate(date).id, expected.id);
        ids.add(expected.id);
      }
      expect(ids[0], ids[3]);
      expect(ids[1], ids[4]);
      expect(ids[2], ids[5]);
    });
  });

  group('v5.3.1 category mastery', () {
    test('thresholds map to levels one through five', () {
      expect(CategoryMastery.levelFor(0), 1);
      expect(CategoryMastery.levelFor(4), 1);
      expect(CategoryMastery.levelFor(5), 2);
      expect(CategoryMastery.levelFor(14), 2);
      expect(CategoryMastery.levelFor(15), 3);
      expect(CategoryMastery.levelFor(29), 3);
      expect(CategoryMastery.levelFor(30), 4);
      expect(CategoryMastery.levelFor(59), 4);
      expect(CategoryMastery.levelFor(60), 5);
      expect(CategoryMastery.levelFor(200), 5);
      expect(CategoryMastery.levelFor(-1), 1);
    });

    test('nextTarget returns the next threshold or null at max level', () {
      expect(CategoryMastery.nextTarget(1), 5);
      expect(CategoryMastery.nextTarget(2), 15);
      expect(CategoryMastery.nextTarget(3), 30);
      expect(CategoryMastery.nextTarget(4), 60);
      expect(CategoryMastery.nextTarget(5), isNull);
      expect(CategoryMastery.nextTarget(0), 5);
    });
  });

  group('v5.3.1 history calendar', () {
    test('counts non-skipped entries inside the month only', () {
      final entries = [
        entry(id: 'a', at: DateTime(2026, 1, 31, 23, 59), outcome: MissionOutcome.done),
        entry(id: 'b', at: DateTime(2026, 2, 1, 0, 1), outcome: MissionOutcome.done),
        entry(id: 'c', at: DateTime(2026, 2, 1, 10), outcome: MissionOutcome.partial),
        entry(id: 'd', at: DateTime(2026, 2, 1, 20), outcome: MissionOutcome.skipped),
        entry(id: 'e', at: DateTime(2026, 2, 2, 12)),
        entry(id: 'f', at: DateTime(2026, 2, 28, 23, 59), outcome: MissionOutcome.done),
        entry(id: 'g', at: DateTime(2026, 3, 1), outcome: MissionOutcome.done),
      ];
      final counts = HistoryCalendar.countsFor(entries, DateTime(2026, 2, 15, 13));
      expect(counts, {
        DateTime(2026, 2, 1): 2,
        DateTime(2026, 2, 2): 1,
        DateTime(2026, 2, 28): 1,
      });
      expect(counts.keys.toList(), [
        DateTime(2026, 2, 1),
        DateTime(2026, 2, 2),
        DateTime(2026, 2, 28),
      ]);
      expect(entries.length, 7);
    });

    test('month boundaries hold across a year change', () {
      final entries = [
        entry(id: 'a', at: DateTime(2025, 12, 31, 23, 59), outcome: MissionOutcome.done),
        entry(id: 'b', at: DateTime(2026, 1, 1), outcome: MissionOutcome.done),
      ];
      expect(HistoryCalendar.monthStart(DateTime(2026, 1, 20, 9)), DateTime(2026, 1, 1));
      expect(HistoryCalendar.countsFor(entries, DateTime(2026, 1)), {
        DateTime(2026, 1, 1): 1,
      });
      expect(HistoryCalendar.countsFor(entries, DateTime(2025, 12)), {
        DateTime(2025, 12, 31): 1,
      });
      expect(HistoryCalendar.countsFor(entries, DateTime(2026, 1), code: 'id'), {
        DateTime(2026, 1, 1): 1,
      });
    });
  });

  group('v5.3.1 csv export', () {
    test('header and simple rows with untracked outcome', () {
      final csv = CsvExport.buildCsv([
        entry(at: DateTime(2026, 1, 1), outcome: MissionOutcome.done),
        entry(id: 'm2', at: DateTime(2026, 1, 2)),
      ]);
      expect(
        csv,
        'id,title,category,outcome,xp,completedAt\n'
        'm1,Drink water,Learning,done,15,2026-01-01T00:00:00.000\n'
        'm2,Drink water,Learning,untracked,15,2026-01-02T00:00:00.000\n',
      );
    });

    test('RFC4180 quoting doubles embedded quotes', () {
      expect(CsvExport.escape('plain'), 'plain');
      expect(CsvExport.escape('a,b'), '"a,b"');
      expect(CsvExport.escape('say "hi"'), '"say ""hi"""');
      expect(CsvExport.escape('one\ntwo'), '"one\ntwo"');
      expect(CsvExport.escape('one\rtwo'), '"one\rtwo"');

      final csv = CsvExport.buildCsv([
        entry(
          id: 'm3',
          title: 'Hello, "world"\nagain',
          category: 'Creative, Arts',
          at: DateTime(2026, 1, 3),
          outcome: MissionOutcome.partial,
        ),
      ]);
      expect(
        csv,
        'id,title,category,outcome,xp,completedAt\n'
        'm3,"Hello, ""world""\nagain","Creative, Arts",partial,15,2026-01-03T00:00:00.000\n',
      );
    });

    test('leading formula characters are neutralized', () {
      for (final prefix in ['=', '+', '-', '@']) {
        expect(CsvExport.escape('${prefix}SUM(A1:A9)'),
            "'${prefix}SUM(A1:A9)");
      }
      // A leading apostrophe must be quoted but not doubled.
      expect(CsvExport.escape("'already quoted"), "'already quoted");
      // Only the first character is treated as a formula marker.
      expect(CsvExport.escape('safe=formula'), 'safe=formula');

      final csv = CsvExport.buildCsv([
        entry(
          id: 'm4',
          title: '=HYPERLINK("http://example.com")',
          at: DateTime(2026, 1, 4),
          outcome: MissionOutcome.done,
        ),
      ]);
      expect(csv, contains("'=HYPERLINK"));
      expect(csv, isNot(contains(',=HYPERLINK')));
    });

    test('empty export keeps the header and code does not alter values', () {
      expect(CsvExport.buildCsv([]), 'id,title,category,outcome,xp,completedAt\n');
      final csv = CsvExport.buildCsv(
        [entry(at: DateTime(2026, 1, 1), outcome: MissionOutcome.done)],
        code: 'id',
      );
      expect(csv.split('\n').length, 3);
      expect(csv, contains('Drink water'));
    });
  });
}
