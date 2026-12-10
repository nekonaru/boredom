import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/models/journal_entry.dart';
import 'package:boredom/models/wish_item.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/services/storage_service.dart';

/// v10.1: journal tags, pinned reflections and the someday list.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
  });

  Future<BoredomProvider> makeProvider() async {
    final provider = BoredomProvider();
    await provider.init();
    return provider;
  }

  group('v10.1 journal tags', () {
    test('write stores tags and an edit without tags keeps them', () async {
      final p = await makeProvider();
      await p.writeJournal(
        'm1',
        'note',
        JournalMood.great,
        tags: ['work', 'focus'],
      );
      expect(p.journalFor('m1')?.tags, ['work', 'focus']);

      await p.writeJournal('m1', 'edited', JournalMood.okay);
      expect(p.journalFor('m1')?.tags, ['work', 'focus']);
      expect(p.journalFor('m1')?.note, 'edited');
    });

    test('parsing trims, lowercases, caps and drops junk', () {
      final entry = JournalEntry.fromJson({
        'missionId': 'm',
        'note': 'n',
        'mood': 'great',
        'writtenAt': DateTime(2026).toIso8601String(),
        'tags': ['  Work ', 'WORK', '', 'x' * 40, 'a', 'b', 'c', 'd'],
      });
      expect(entry.tags.length, lessThanOrEqualTo(5));
      expect(entry.tags, contains('work'));
      expect(entry.tags, isNot(contains('')));
      expect(entry.tags.every((t) => t.length <= 24), isTrue);
    });

    test('a hostile tags value yields no tags instead of throwing', () {
      final entry = JournalEntry.fromJson({
        'missionId': 'm',
        'note': 'n',
        'mood': 'great',
        'writtenAt': DateTime(2026).toIso8601String(),
        'tags': {'a': 1},
      });
      expect(entry.tags, isEmpty);
    });

    test('old entries without tags parse as empty', () {
      final entry = JournalEntry.fromJson({
        'missionId': 'm',
        'note': 'n',
        'mood': 'meh',
        'writtenAt': DateTime(2026).toIso8601String(),
      });
      expect(entry.tags, isEmpty);
    });

    test('tags survive a JSON round trip', () {
      final entry = JournalEntry(
        missionId: 'm',
        note: 'n',
        mood: JournalMood.great,
        writtenAt: _epoch,
        tags: const ['a', 'b'],
      );
      final parsed = JournalEntry.fromJson(
        jsonDecode(jsonEncode(entry.toJson())) as Map<String, dynamic>,
      );
      expect(parsed.tags, ['a', 'b']);
    });
  });

  group('v10.1 pinned reflections', () {
    test('toggle persists and survives a backup round trip', () async {
      final p = await makeProvider();
      await p.writeJournal('m1', 'one', JournalMood.great);
      await p.togglePinnedJournal('m1');
      expect(p.pinnedJournalIds, {'m1'});

      final fresh = await makeProvider();
      expect(fresh.pinnedJournalIds, {'m1'});

      final backup = await p.exportBackup();
      final restored = await makeProvider();
      expect(await restored.importBackup(backup), isTrue);
      expect(restored.pinnedJournalIds, {'m1'});

      await p.togglePinnedJournal('m1');
      expect(p.pinnedJournalIds, isEmpty);
    });
  });

  group('v10.1 someday list', () {
    test('add, remove and convert into a mission', () async {
      final p = await makeProvider();
      await p.addWish('  learn to skate  ');
      await p.addWish('   ');
      expect(p.wishes.length, 1);
      expect(p.wishes.first.text, 'learn to skate');

      final id = p.wishes.first.id;
      await p.wishToMission(id);
      expect(p.wishes, isEmpty);
      expect(p.customMissions.any((m) => m.title == 'learn to skate'), isTrue);

      await p.addWish('second');
      await p.removeWish(p.wishes.first.id);
      expect(p.wishes, isEmpty);
    });

    test('persists and travels in the backup', () async {
      final p = await makeProvider();
      await p.addWish('try pottery');

      final fresh = await makeProvider();
      expect(fresh.wishes.single.text, 'try pottery');

      final backup = await p.exportBackup();
      final restored = await makeProvider();
      expect(await restored.importBackup(backup), isTrue);
      expect(restored.wishes.single.text, 'try pottery');
    });

    test('hostile backup values are dropped safely', () async {
      final p = await makeProvider();
      await p.writeJournal('m1', 'real', JournalMood.great);
      final data = jsonDecode(await p.exportBackup()) as Map<String, dynamic>;
      data['wishes'] = [
        {'text': 'ok', 'id': 'a'},
        {'text': '', 'id': 'b'},
        {'text': 42, 'id': 7},
        {'text': 'no id'},
        'not-a-map',
        42,
      ];
      // Junk, duplicates and ids with no matching reflection are dropped.
      data['pinnedJournal'] = [
        'm1',
        42,
        {'x': 1},
        'unknown',
        'm1',
      ];
      final restored = await makeProvider();
      expect(await restored.importBackup(jsonEncode(data)), isTrue);
      expect(restored.wishes.map((w) => w.text), ['ok']);
      expect(restored.pinnedJournalIds, {'m1'});
    });

    test('a wish is capped at the model limit', () async {
      final p = await makeProvider();
      await p.addWish('x' * 500);
      expect(p.wishes.single.text.length, WishItem.maxLength);
    });
  });
}

final DateTime _epoch = DateTime.fromMillisecondsSinceEpoch(0);
