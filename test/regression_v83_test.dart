import 'package:flutter_test/flutter_test.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/widgets/category_radar.dart';

/// v8.3: category titles and the radar math.
void main() {
  group('v8.3 radar', () {
    test('empty or all-zero counts draw nothing', () {
      expect(CategoryRadar.valuesFor({}), [0, 0, 0, 0, 0, 0]);
      expect(CategoryRadar.valuesFor({'a': 0}), [0, 0, 0, 0, 0, 0]);
    });

    test('normalizes to the strongest category, strongest first', () {
      final values = CategoryRadar.valuesFor({'a': 10, 'b': 20, 'c': 5});
      expect(values, [1.0, 0.5, 0.25, 0, 0, 0]);
      expect(CategoryRadar.labelsFor({'a': 10, 'b': 20, 'c': 5}), [
        'b',
        'a',
        'c',
        '',
        '',
        '',
      ]);
    });

    test('caps at the requested number of axes', () {
      final counts = {for (var i = 0; i < 10; i++) 'c$i': i + 1};
      expect(CategoryRadar.valuesFor(counts).length, 6);
      expect(CategoryRadar.labelsFor(counts).length, 6);
      // The strongest of the ten leads.
      expect(CategoryRadar.labelsFor(counts).first, 'c9');
    });
  });

  group('v8.3 mastery titles', () {
    test('every level has a distinct localized title', () {
      final en = AppStrings('en');
      final id = AppStrings('id');
      final enTitles = <String>{};
      for (var level = 1; level <= 5; level++) {
        enTitles.add(en.masteryTitle(level));
        expect(id.masteryTitle(level), isNot(en.masteryTitle(level)));
      }
      expect(enTitles.length, 5);
      // Out-of-range levels stay inside the table.
      expect(en.masteryTitle(0), en.masteryTitle(1));
      expect(en.masteryTitle(99), en.masteryTitle(5));
    });
  });
}
