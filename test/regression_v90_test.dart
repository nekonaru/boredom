import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/utils/app_theme.dart';
import 'package:boredom/widgets/celebration.dart';

/// v9.0: one celebration at a time, and a palette that is readable.
void main() {
  group('v9.0 celebration queue', () {
    testWidgets('a second celebration waits for the first', (tester) async {
      resetCelebrationsForTest();
      await tester.pumpWidget(
        ChangeNotifierProvider<ThemeProvider>.value(
          value: ThemeProvider.instance,
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () {
                  showCelebration(context, emoji: 'a', title: 'first');
                  showCelebration(context, emoji: 'b', title: 'second');
                },
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('go'));
      await tester.pump();
      // Only one overlay exists, so the cards and confetti never stack.
      expect(find.text('first'), findsOneWidget);
      expect(find.text('second'), findsNothing);

      await tester.pump(const Duration(milliseconds: 2700));
      await tester.pump();
      expect(find.text('first'), findsNothing);
      expect(find.text('second'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2700));
      await tester.pump();
      expect(find.text('second'), findsNothing);
      resetCelebrationsForTest();
    });
  });

  group('v9.0 readable palette', () {
    test('the label on an accent is always the stronger one', () {
      for (final accent in ThemeProvider.accents) {
        final label = AppPalette.labelOn(accent);
        final other = label == const Color(0xFFFFFFFF)
            ? const Color(0xFF000000)
            : const Color(0xFFFFFFFF);
        expect(
          AppPalette.contrastRatio(label, accent),
          greaterThanOrEqualTo(AppPalette.contrastRatio(other, accent)),
        );
      }
    });

    test('accent text is derived to be readable, not guessed', () {
      for (final accent in ThemeProvider.accents) {
        final light = AppPalette.light(accent);
        final dark = AppPalette.dark(accent);
        expect(
          AppPalette.contrastRatio(light.accentText, light.surfaceElevated),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          AppPalette.contrastRatio(dark.accentText, dark.surfaceElevated),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  });
}
