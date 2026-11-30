import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/models/mission.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/services/mission_catalog.dart';
import 'package:boredom/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
  });

  Future<BoredomProvider> seededProvider() async {
    final provider = BoredomProvider();
    await provider.addCustomMission('Legacy', 'Seeded mission', 20);
    provider.currentMission = MissionInstance(
      mission: MissionCatalog.all.first,
      missionNumber: 1,
    );
    await provider.completeMission();
    return provider;
  }

  Map<String, dynamic> asMap(String text) =>
      jsonDecode(text) as Map<String, dynamic>;

  group('Unified backup parsing keeps imports working', () {
    test('a v3 backup still imports', () async {
      final source = await seededProvider();
      final backup = await source.exportBackup();
      expect(asMap(backup)['version'], 3);

      final fresh = BoredomProvider();
      expect(await fresh.importBackup(backup), isTrue);
      expect(fresh.progress.totalXp, source.progress.totalXp);
      expect(fresh.history.length, source.history.length);
      expect(fresh.customMissions.single.title, 'Legacy');
    });

    test('v2 and v1 backups still import', () async {
      final source = await seededProvider();
      final original = asMap(await source.exportBackup());

      final v2 = Map<String, dynamic>.from(original)..['version'] = 2;
      final freshV2 = BoredomProvider();
      expect(await freshV2.importBackup(jsonEncode(v2)), isTrue);
      expect(freshV2.progress.totalXp, source.progress.totalXp);
      expect(freshV2.history.length, source.history.length);
      expect(freshV2.customMissions.single.title, 'Legacy');

      final v1 = Map<String, dynamic>.from(original)..remove('version');
      final freshV1 = BoredomProvider();
      expect(await freshV1.importBackup(jsonEncode(v1)), isTrue);
      expect(freshV1.progress.totalXp, source.progress.totalXp);
      expect(freshV1.history.length, source.history.length);
      expect(freshV1.customMissions.single.title, 'Legacy');
    });
  });

  group('Backup preview keeps its output format', () {
    test('shows the same counts and export date', () {
      final text = jsonEncode(<String, dynamic>{
        'app': 'boredom',
        'version': 3,
        'exportedAt': '2026-01-02T03:04:05.000',
        'progress': <String, dynamic>{'totalXp': 10},
        'history': <dynamic>[{}, {}, {}],
        'achievements': <dynamic>[{}],
        'journal': <dynamic>[{}, {}],
        'saved': <dynamic>[{}],
      });

      expect(
        BoredomProvider().backupPreview(text),
        '3 | 1 | 2 | 1 | 2026-01-02T03:04:05.000',
      );
      expect(
        BoredomProvider().backupPreview('  $text  '),
        '3 | 1 | 2 | 1 | 2026-01-02T03:04:05.000',
      );
    });

    test('missing collections count as zero and a non-string date is blank',
        () {
      final text = jsonEncode(<String, dynamic>{
        'app': 'boredom',
        'version': 1,
        'progress': <String, dynamic>{'totalXp': 10},
        'exportedAt': 123,
      });
      expect(BoredomProvider().backupPreview(text), '0 | 0 | 0 | 0 | ');
    });
  });

  group('Hostile backups fail without mutating state', () {
    Future<void> expectRefused(BoredomProvider provider, String text) async {
      final xpBefore = provider.progress.totalXp;
      final historyBefore = provider.history.length;
      final customBefore = provider.customMissions.length;

      expect(provider.backupPreview(text), isEmpty);
      expect(await provider.importBackup(text), isFalse);
      expect(provider.progress.totalXp, xpBefore);
      expect(provider.history.length, historyBefore);
      expect(provider.customMissions.length, customBefore);
    }

    test('an oversized payload is refused by both preview and import',
        () async {
      final provider = await seededProvider();
      final huge =
          '{"app":"boredom","progress":{},"pad":"${'x' * (3 * 1024 * 1024)}"}';
      await expectRefused(provider, huge);
    });

    test('deep nesting is refused by both preview and import', () async {
      final provider = await seededProvider();
      final deep =
          '{"app":"boredom","progress":{},"deep":${'[' * 500}${']' * 500}}';
      await expectRefused(provider, deep);
    });

    test('a wrong app key is refused by both preview and import', () async {
      final provider = await seededProvider();
      final wrong = jsonEncode(<String, dynamic>{
        'app': 'other',
        'version': 3,
        'exportedAt': '2026-01-02T03:04:05.000',
        'progress': <String, dynamic>{'totalXp': 10},
        'history': <dynamic>[{}],
      });
      await expectRefused(provider, wrong);
    });
  });
}
