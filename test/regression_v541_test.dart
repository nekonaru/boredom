import 'package:flutter_test/flutter_test.dart';

import 'package:boredom/services/backup_validator.dart';

void main() {
  group('BackupValidator.validate acceptance', () {
    test('accepts a version 3 payload', () {
      final data = BackupValidator.validate(
        '{"app":"boredom","version":3,"exportedAt":"2026-01-02T03:04:05",'
        '"progress":{"totalXp":120,"categoryCounts":{"home":4}},'
        '"history":[],"achievements":[],"journal":[],"saved":[]}',
      );
      expect(data, isNotNull);
      expect(BackupValidator.versionOf(data!), 3);
      expect(data['progress']['totalXp'], 120);
    });

    test('accepts a version 2 payload with only progress', () {
      final data = BackupValidator.validate(
        '{"app":"boredom","version":2,"progress":{"totalXp":50}}',
      );
      expect(data, isNotNull);
      expect(BackupValidator.versionOf(data!), 2);
    });

    test('accepts a version 1 payload with no version key', () {
      final data = BackupValidator.validate(
        '{"app":"boredom","progress":{"totalXp":10}}',
      );
      expect(data, isNotNull);
      expect(BackupValidator.versionOf(data!), 1);
    });

    test('tolerates unknown keys and nested values', () {
      final data = BackupValidator.validate(
        '{"app":"boredom","version":3,"progress":{},'
        '"future":{"flag":true,"items":[1,2,3]},"unknown":"kept"}',
      );
      expect(data, isNotNull);
      expect(data!['future'], isA<Map>());
      expect(data['unknown'], 'kept');
    });
  });

  group('BackupValidator.validate rejection', () {
    test('rejects oversize text using the default limit', () {
      final huge = '{"app":"boredom","progress":{},'
          '"pad":"${'x' * (2 * 1024 * 1024)}"}';
      expect(BackupValidator.validate(huge), isNull);
    });

    test('rejects text over a custom maxLength', () {
      expect(
        BackupValidator.validate(
          '{"app":"boredom","progress":{},"pad":"12345"}',
          maxLength: 40,
        ),
        isNull,
      );
    });

    test('rejects JSON nested deeper than the default limit', () {
      final deep = '{"app":"boredom","progress":{},"deep":'
          '${'[' * 100}${']' * 100}}';
      expect(BackupValidator.validate(deep), isNull);
    });

    test('rejects JSON nested deeper than a custom maxDepth', () {
      const deep = '{"app":"boredom","progress":{},"deep":[[[[]]]]}';
      expect(BackupValidator.validate(deep, maxDepth: 3), isNull);
      expect(BackupValidator.validate(deep, maxDepth: 8), isNotNull);
    });

    test('rejects a non-map root', () {
      expect(BackupValidator.validate('[1,2,3]'), isNull);
      expect(BackupValidator.validate('null'), isNull);
    });

    test('rejects a wrong app key', () {
      expect(
        BackupValidator.validate('{"app":"other","progress":{}}'),
        isNull,
      );
    });

    test('rejects a missing or non-map progress', () {
      expect(BackupValidator.validate('{"app":"boredom"}'), isNull);
      expect(
        BackupValidator.validate('{"app":"boredom","progress":"nope"}'),
        isNull,
      );
    });

    test('rejects non-list history and achievements when present', () {
      expect(
        BackupValidator.validate(
          '{"app":"boredom","progress":{},"history":{}}',
        ),
        isNull,
      );
      expect(
        BackupValidator.validate(
          '{"app":"boredom","progress":{},"achievements":"x"}',
        ),
        isNull,
      );
    });

    test('rejects negative XP and negative counts inside progress', () {
      expect(
        BackupValidator.validate(
          '{"app":"boredom","progress":{"totalXp":-1}}',
        ),
        isNull,
      );
      expect(
        BackupValidator.validate(
          '{"app":"boredom","progress":{"categoryCounts":{"home":-2}}}',
        ),
        isNull,
      );
    });

    test('rejects NaN and Infinity numbers', () {
      expect(
        BackupValidator.validate(
          '{"app":"boredom","progress":{},"bad":NaN}',
        ),
        isNull,
      );
      expect(
        BackupValidator.validate(
          '{"app":"boredom","progress":{},"bad":1e999}',
        ),
        isNull,
      );
    });
  });

  group('BackupValidator.versionOf', () {
    test('defaults to 1 for a missing or odd version', () {
      expect(BackupValidator.versionOf(<String, dynamic>{}), 1);
      expect(
        BackupValidator.versionOf(<String, dynamic>{'version': 'three'}),
        1,
      );
    });

    test('returns the stored version', () {
      expect(BackupValidator.versionOf(<String, dynamic>{'version': 1}), 1);
      expect(BackupValidator.versionOf(<String, dynamic>{'version': 2}), 2);
      expect(BackupValidator.versionOf(<String, dynamic>{'version': 3}), 3);
      expect(BackupValidator.versionOf(<String, dynamic>{'version': 3.0}), 3);
      expect(BackupValidator.currentVersion, 3);
    });
  });

  group('BackupValidator.summary', () {
    test('shows counts and the export date', () {
      final text = BackupValidator.summary(<String, dynamic>{
        'history': [1, 2],
        'achievements': [1],
        'journal': [],
        'saved': [1, 2, 3],
        'exportedAt': '2026-01-02T03:04:05',
      });
      expect(text, contains('history: 2'));
      expect(text, contains('achievements: 1'));
      expect(text, contains('journal: 0'));
      expect(text, contains('saved: 3'));
      expect(text, contains('2026-01-02T03:04:05'));
    });

    test('uses safe defaults for missing values', () {
      final text = BackupValidator.summary(<String, dynamic>{});
      expect(text, contains('history: 0'));
      expect(text, contains('achievements: 0'));
      expect(text, contains('journal: 0'));
      expect(text, contains('saved: 0'));
      expect(text, contains('unknown'));
    });
  });
}
