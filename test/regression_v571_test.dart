import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/models/journal_entry.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/services/history_filter.dart';
import 'package:boredom/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
  });

  group('v5.7.1 history filter state', () {
    test('defaults are clean and the revision starts at zero', () {
      final p = BoredomProvider();
      expect(p.historyQuery, '');
      expect(p.historyRange, HistoryRange.all);
      expect(p.historyOutcome, HistoryFilter.all);
      expect(p.historySort, HistorySort.newestFirst);
      expect(p.historyFilterRevision, 0);
    });

    test('each setter changes its value, notifies, and bumps revision', () {
      final p = BoredomProvider();
      var notifications = 0;
      p.addListener(() => notifications++);

      p.setHistoryQuery('morning walk');
      expect(p.historyQuery, 'morning walk');
      expect(notifications, 1);
      expect(p.historyFilterRevision, 1);

      p.setHistoryRange(HistoryRange.week);
      expect(p.historyRange, HistoryRange.week);
      expect(notifications, 2);
      expect(p.historyFilterRevision, 2);

      p.setHistoryOutcome(HistoryFilter.partial);
      expect(p.historyOutcome, HistoryFilter.partial);
      expect(notifications, 3);
      expect(p.historyFilterRevision, 3);

      p.setHistorySort(HistorySort.xpHighest);
      expect(p.historySort, HistorySort.xpHighest);
      expect(notifications, 4);
      expect(p.historyFilterRevision, 4);
    });

    test('setHistoryQuery trims but preserves the original case', () {
      final p = BoredomProvider();
      p.setHistoryQuery('  StReEt WaLk  ');
      expect(p.historyQuery, 'StReEt WaLk');
      expect(p.historyFilterRevision, 1);
    });

    test('no-op setter assignments leave the revision flat', () {
      final p = BoredomProvider();
      p.setHistoryQuery('title');
      p.setHistoryRange(HistoryRange.today);
      p.setHistoryOutcome(HistoryFilter.done);
      p.setHistorySort(HistorySort.oldestFirst);
      final revision = p.historyFilterRevision;

      p.setHistoryQuery('  title  ');
      p.setHistoryRange(HistoryRange.today);
      p.setHistoryOutcome(HistoryFilter.done);
      p.setHistorySort(HistorySort.oldestFirst);

      expect(p.historyFilterRevision, revision);
    });

    test('clearHistoryFilters restores all defaults and bumps once', () {
      final p = BoredomProvider();
      p.setHistoryQuery('x');
      p.setHistoryRange(HistoryRange.month);
      p.setHistoryOutcome(HistoryFilter.skipped);
      p.setHistorySort(HistorySort.oldestFirst);
      var notifications = 0;
      p.addListener(() => notifications++);
      final before = p.historyFilterRevision;

      p.clearHistoryFilters();

      expect(p.historyQuery, '');
      expect(p.historyRange, HistoryRange.all);
      expect(p.historyOutcome, HistoryFilter.all);
      expect(p.historySort, HistorySort.newestFirst);
      expect(p.historyFilterRevision, before + 1);
      expect(notifications, 1);

      p.clearHistoryFilters();
      expect(p.historyFilterRevision, before + 1);
    });

    test('applyHistoryArgument maps range words case insensitively', () {
      final p = BoredomProvider();
      p.applyHistoryArgument('TODAY');
      expect(p.historyRange, HistoryRange.today);
      expect(p.historyFilterRevision, 1);

      p.applyHistoryArgument('week');
      expect(p.historyRange, HistoryRange.week);
      expect(p.historyFilterRevision, 2);

      p.applyHistoryArgument('MONTH');
      expect(p.historyRange, HistoryRange.month);
      expect(p.historyFilterRevision, 3);

      p.applyHistoryArgument('all');
      expect(p.historyRange, HistoryRange.all);
      expect(p.historyFilterRevision, 4);

      expect(p.historyOutcome, HistoryFilter.all);
      expect(p.historyQuery, '');
    });

    test('applyHistoryArgument maps outcome words case insensitively', () {
      final p = BoredomProvider();
      p.applyHistoryArgument('DONE');
      expect(p.historyOutcome, HistoryFilter.done);
      expect(p.historyFilterRevision, 1);

      p.applyHistoryArgument('partial');
      expect(p.historyOutcome, HistoryFilter.partial);
      expect(p.historyFilterRevision, 2);

      p.applyHistoryArgument('SKIPPED');
      expect(p.historyOutcome, HistoryFilter.skipped);
      expect(p.historyFilterRevision, 3);

      p.applyHistoryArgument('untracked');
      expect(p.historyOutcome, HistoryFilter.untracked);
      expect(p.historyFilterRevision, 4);

      expect(p.historyRange, HistoryRange.all);
      expect(p.historyQuery, '');
    });

    test('applyHistoryArgument maps arbitrary text to a query', () {
      final p = BoredomProvider();
      var notifications = 0;
      p.addListener(() => notifications++);

      p.applyHistoryArgument('Morning Walk');

      expect(p.historyQuery, 'morning walk');
      expect(p.historyRange, HistoryRange.all);
      expect(p.historyOutcome, HistoryFilter.all);
      expect(p.historyFilterRevision, 1);
      expect(notifications, 1);
    });

    test('applyHistoryArgument ignores null and unchanged values', () {
      final p = BoredomProvider();
      var notifications = 0;
      p.addListener(() => notifications++);

      p.applyHistoryArgument(null);
      expect(notifications, 0);
      expect(p.historyFilterRevision, 0);

      p.applyHistoryArgument('all');
      expect(notifications, 0);
      expect(p.historyFilterRevision, 0);

      p.applyHistoryArgument('WEEK');
      expect(notifications, 1);
      expect(p.historyFilterRevision, 1);

      p.applyHistoryArgument('week');
      expect(notifications, 1);
      expect(p.historyFilterRevision, 1);
    });
  });

  group('v5.7.1 journal deletion', () {
    test('deleteJournal removes only the target and persists the rest',
        () async {
      final p = BoredomProvider();
      await p.init();
      await p.writeJournal('a', 'note a', JournalMood.great);
      await p.writeJournal('b', 'note b', JournalMood.okay);
      await p.writeJournal('c', 'note c', JournalMood.meh);
      var notifications = 0;
      p.addListener(() => notifications++);

      await p.deleteJournal('b');

      expect(p.journal.map((e) => e.missionId), ['a', 'c']);
      expect(p.journalFor('b'), isNull);
      expect(notifications, 1);
      final stored = await StorageService.instance.loadJournal();
      expect(stored.map((e) => e.missionId), ['a', 'c']);
    });

    test('deleteJournal is a no-op for an unknown id', () async {
      final p = BoredomProvider();
      await p.init();
      await p.writeJournal('a', 'note a', JournalMood.great);
      final before = List<JournalEntry>.from(p.journal);
      var notifications = 0;
      p.addListener(() => notifications++);

      await p.deleteJournal('missing');

      expect(p.journal, before);
      expect(notifications, 0);
      final stored = await StorageService.instance.loadJournal();
      expect(stored.map((e) => e.missionId), ['a']);
    });

    test('write then delete round trips to an empty journal', () async {
      final p = BoredomProvider();
      await p.init();
      await p.writeJournal('a', 'note a', JournalMood.great);
      expect(p.journal, hasLength(1));

      await p.deleteJournal('a');
      expect(p.journal, isEmpty);

      final fresh = BoredomProvider();
      await fresh.init();
      expect(fresh.journal, isEmpty);
    });
  });
}
