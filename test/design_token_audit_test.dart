import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:boredom/widgets/kit.dart';

/// Guards the design-token consolidation in the widget layer.
///
/// Audited values must come from AppKit so spacing, radius, and body text
/// stay consistent across the app. The scan reads source files relative to
/// the package root, which is the working directory used by flutter test.
void main() {
  const auditedWidgets = <String>[
    'lib/widgets/daily_challenge_card.dart',
    'lib/widgets/achievement_badge.dart',
    'lib/widgets/quest_chain_section.dart',
    'lib/widgets/selector_row.dart',
    'lib/widgets/inbox_section.dart',
    'lib/widgets/v53_sections.dart',
    'lib/widgets/mission_sheet.dart',
  ];

  // Each pattern matches a raw literal only. Token usages such as
  // AppKit.lg or AppKit.rMd do not match and are allowed.
  final banned = <RegExp, String>{
    RegExp(r'EdgeInsets\.all\(16\)'): 'EdgeInsets.all(16) -> AppKit.lg',
    RegExp(r'EdgeInsets\.all\(12\)'): 'EdgeInsets.all(12) -> AppKit.md',
    RegExp(r'BorderRadius\.circular\(14\)'):
        'BorderRadius.circular(14) -> AppKit.rMd',
    RegExp(r'BorderRadius\.circular\(18\)'):
        'BorderRadius.circular(18) -> AppKit.rXl',
    RegExp(r'fontSize:\s*13(?![0-9.])'): 'fontSize: 13 -> AppKit.fsBody',
  };

  test('widget files use AppKit tokens for audited raw values', () {
    final offenders = <String>[];
    for (final path in auditedWidgets) {
      final file = File(path);
      if (!file.existsSync()) {
        offenders.add('$path: file is missing');
        continue;
      }
      final source = file.readAsStringSync();
      for (final entry in banned.entries) {
        for (final match in entry.key.allMatches(source)) {
          final line = source.substring(0, match.start).split('\n').length;
          offenders.add('$path:$line ${entry.value}');
        }
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'Replace these raw values with AppKit tokens: ${offenders.join(', ')}',
    );
  });

  test('spacing and radius token scales ascend', () {
    expect(AppKit.xs, lessThan(AppKit.sm));
    expect(AppKit.sm, lessThan(AppKit.md));
    expect(AppKit.md, lessThan(AppKit.lg));
    expect(AppKit.lg, lessThan(AppKit.xl));
    expect(AppKit.xl, lessThan(AppKit.xxl));

    expect(AppKit.rSm, lessThan(AppKit.rMd));
    expect(AppKit.rMd, lessThan(AppKit.rLg));
    expect(AppKit.rLg, lessThan(AppKit.rXl));
    expect(AppKit.rXl, lessThan(AppKit.rPill));
  });
}
