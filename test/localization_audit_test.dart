import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:boredom/l10n/app_strings.dart';

/// Guards the localization debt fixed in v5.6.0.
///
/// User-facing text belongs in AppStrings or in a bilingual content catalog.
/// The audit looks for multi-word English literals in UI slots and fails when
/// one slips back into a screen or widget. Single words, abbreviations, emoji
/// and identifiers are intentionally ignored because they are language
/// neutral or already translated through a helper.
void main() {
  const skipFiles = <String>{
    'app_strings.dart',
    'achievement_catalog.dart',
    'boredom_rank.dart',
    'daily_challenge_catalog.dart',
    'mission_catalog.dart',
    'mission_guide.dart',
    'mission_pack_catalog.dart',
    'quest_chain_catalog.dart',
    'weekly_challenge.dart',
  };

  final uiSlot = RegExp(
    r'(?:Text|label|tooltip|title|subtitle|hintText|labelText|semanticsLabel)'
    r"\s*:\s*(?:const\s*)?'([^']{4,})'",
  );
  // Direct constructor calls were the blind spot: `Text('385 days of
  // activity')` slipped past the slot pattern because there is no colon.
  final directCall = RegExp(r"Text\(\s*(?:const\s*)?'([^']{4,})'");
  final multiWord = RegExp(r'[A-Za-z]{3} [A-Za-z]{3}');

  test('no hardcoded multi-word UI text outside the string table', () {
    final offenders = <String>[];
    final root = Directory('lib');
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final name = entity.uri.pathSegments.last;
      if (skipFiles.contains(name)) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final literal =
            uiSlot.firstMatch(lines[i])?.group(1) ??
            directCall.firstMatch(lines[i])?.group(1);
        if (literal == null) continue;
        if (multiWord.hasMatch(literal)) {
          offenders.add('$name:${i + 1} $literal');
        }
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'Move these literals to AppStrings: ${offenders.join(', ')}',
    );
  });

  test('v5.6 strings exist and differ between English and Indonesian', () {
    final en = AppStrings('en');
    final id = AppStrings('id');
    final pairs = <(String, String)>[
      (en.loadFailedTitle, id.loadFailedTitle),
      (en.loadFailedDesc, id.loadFailedDesc),
      (en.tryAgain, id.tryAgain),
      (en.pinAchievement, id.pinAchievement),
      (en.unpinAchievement, id.unpinAchievement),
      (en.pinAchievementNamed('X'), id.pinAchievementNamed('X')),
      (en.unpinAchievementNamed('X'), id.unpinAchievementNamed('X')),
      (en.categoryNameHint, id.categoryNameHint),
    ];
    for (final pair in pairs) {
      expect(pair.$1, isNotEmpty);
      expect(pair.$2, isNotEmpty);
      expect(pair.$1, isNot(pair.$2));
    }
  });
}
