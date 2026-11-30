import 'package:flutter_test/flutter_test.dart';

import 'package:boredom/services/internal_router.dart';

void main() {
  group('v5.5.1 internal router parse', () {
    test('parses all six canonical routes', () {
      final cases = <String, AppRoute>{
        'boredom://home': AppRoute.home,
        'boredom://missions': AppRoute.missions,
        'boredom://stats': AppRoute.stats,
        'boredom://achievements': AppRoute.achievements,
        'boredom://collection': AppRoute.collection,
        'boredom://profile': AppRoute.profile,
      };

      for (final entry in cases.entries) {
        final link = InternalRouter.parse(entry.key);
        expect(link, isNotNull, reason: entry.key);
        expect(link!.route, entry.value, reason: entry.key);
        expect(link.argument, isNull, reason: entry.key);
      }
    });

    test('maps aliases to their canonical routes', () {
      final history = InternalRouter.parse('boredom://history');
      expect(history, isNotNull);
      expect(history!.route, AppRoute.missions);

      final badges = InternalRouter.parse('boredom://badges');
      expect(badges, isNotNull);
      expect(badges!.route, AppRoute.achievements);
    });

    test('matches scheme and host case insensitively', () {
      final mixed = InternalRouter.parse('BoReDoM://MiSsIoNs/DaIlY');
      expect(mixed, isNotNull);
      expect(mixed!.route, AppRoute.missions);
      expect(mixed.argument, 'DaIlY');

      final alias = InternalRouter.parse('BOREDOM://HISTORY');
      expect(alias, isNotNull);
      expect(alias!.route, AppRoute.missions);
    });

    test('parses one optional argument segment', () {
      final link = InternalRouter.parse('boredom://missions/daily');
      expect(link, isNotNull);
      expect(link!.route, AppRoute.missions);
      expect(link.argument, 'daily');

      final versioned = InternalRouter.parse('boredom://collection/v5.5.1');
      expect(versioned, isNotNull);
      expect(versioned!.argument, 'v5.5.1');
    });

    test('InternalLink has a const constructor', () {
      const bare = InternalLink(AppRoute.home);
      const withArgument = InternalLink(AppRoute.missions, 'daily');
      expect(bare.route, AppRoute.home);
      expect(bare.argument, isNull);
      expect(withArgument.argument, 'daily');
    });
  });

  group('v5.5.1 internal router build', () {
    test('builds canonical lowercase links', () {
      for (final route in AppRoute.values) {
        expect(InternalRouter.build(route), 'boredom://${route.name}');
      }
      expect(
        InternalRouter.build(AppRoute.missions, argument: 'DAILY'),
        'boredom://missions/daily',
      );
      expect(InternalRouter.scheme, 'boredom');
    });

    test('round trips every route with and without an argument', () {
      for (final route in AppRoute.values) {
        final bareLink = InternalRouter.build(route);
        final bare = InternalRouter.parse(bareLink);
        expect(bare, isNotNull, reason: bareLink);
        expect(bare!.route, route, reason: bareLink);
        expect(bare.argument, isNull, reason: bareLink);

        final built = InternalRouter.build(route, argument: 'Weekly-7');
        final parsed = InternalRouter.parse(built);
        expect(parsed, isNotNull, reason: built);
        expect(parsed!.route, route, reason: built);
        expect(parsed.argument, 'weekly-7', reason: built);
      }
    });

    test('ignores unsafe arguments', () {
      final unsafe = <String>[
        '',
        '..',
        '../stats',
        'a/b',
        'a?b',
        'a#b',
        'a\\b',
        'a b',
        'a:b',
        'a%2Eb',
        String.fromCharCode(10),
        'caf\u00e9',
      ];

      for (final argument in unsafe) {
        expect(
          InternalRouter.build(AppRoute.missions, argument: argument),
          'boredom://missions',
          reason: argument,
        );
      }
    });

    test('drops an argument that would exceed the length limit', () {
      final longArgument = 'a' * 256;
      expect(
        InternalRouter.build(AppRoute.home, argument: longArgument),
        'boredom://home',
      );
    });
  });

  group('v5.5.1 internal router rejection', () {
    test('rejects empty input', () {
      expect(InternalRouter.parse(''), isNull);
    });

    test('rejects input longer than 256 characters', () {
      final suffix = 'a' * 250;
      final tooLong = 'boredom://home/$suffix';
      expect(tooLong.length, greaterThan(256));
      expect(InternalRouter.parse(tooLong), isNull);
    });

    test('accepts input at exactly 256 characters', () {
      final prefix = 'boredom://home/';
      final atLimit = prefix + 'a' * (256 - prefix.length);
      expect(atLimit.length, 256);
      expect(InternalRouter.parse(atLimit), isNotNull);
    });

    test('rejects control characters', () {
      for (final codeUnit in <int>[0, 10, 13, 31, 127]) {
        final input = 'boredom://home${String.fromCharCode(codeUnit)}';
        expect(InternalRouter.parse(input), isNull, reason: '$codeUnit');
      }
    });

    test('rejects other schemes and malformed separators', () {
      for (final input in <String>[
        'other://home',
        'boredom2://home',
        'http://boredom',
        'boredom:/home',
        'boredom//home',
        '://home',
        'boredom://',
      ]) {
        expect(InternalRouter.parse(input), isNull, reason: input);
      }
    });

    test('rejects unknown hosts', () {
      for (final input in <String>[
        'boredom://unknown',
        'boredom://mission',
        'boredom://badge',
        'boredom://homepage',
      ]) {
        expect(InternalRouter.parse(input), isNull, reason: input);
      }
    });

    test('rejects query and fragment markers', () {
      expect(InternalRouter.parse('boredom://home?x=1'), isNull);
      expect(InternalRouter.parse('boredom://home#frag'), isNull);
      expect(InternalRouter.parse('boredom://missions/daily?x=1'), isNull);
    });

    test('rejects dot-dot traversal', () {
      for (final input in <String>[
        'boredom://home/..',
        'boredom://home/../stats',
        'boredom://missions/..%2Fstats',
        'boredom://home/a..b',
      ]) {
        expect(InternalRouter.parse(input), isNull, reason: input);
      }
    });

    test('rejects empty arguments', () {
      expect(InternalRouter.parse('boredom://home/'), isNull);
      expect(InternalRouter.parse('boredom://home//daily'), isNull);
    });

    test('rejects more than one path segment', () {
      for (final input in <String>[
        'boredom://missions/daily/extra',
        'boredom://missions/daily//extra',
      ]) {
        expect(InternalRouter.parse(input), isNull, reason: input);
      }
    });

    test('rejects backslashes', () {
      expect(InternalRouter.parse('boredom://home\\daily'), isNull);
      expect(InternalRouter.parse('boredom://home\\'), isNull);
    });

    test('rejects unsafe arguments', () {
      for (final input in <String>[
        'boredom://home/a b',
        'boredom://home/a%20b',
        'boredom://home/a+b',
        'boredom://home/caf\u00e9',
      ]) {
        expect(InternalRouter.parse(input), isNull, reason: input);
      }
    });
  });
}
