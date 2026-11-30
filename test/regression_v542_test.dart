import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/widgets/accessible.dart';
import 'package:boredom/widgets/coachmark.dart';

Widget withStrings(Widget child) => ChangeNotifierProvider.value(
      value: LanguageProvider.instance,
      child: child,
    );

void main() {
  group('v5.4.2 accessible widgets', () {
    testWidgets('icon button exposes tooltip and semantics label',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AccessibleIconButton(
                icon: Icons.settings,
                tooltip: 'Open settings',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.byTooltip('Open settings'), findsOneWidget);
      expect(find.bySemanticsLabel('Open settings'), findsOneWidget);

      final size = tester.getSize(find.byType(IconButton));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));

      semantics.dispose();
    });

    testWidgets('card exposes its semantic label', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AccessibleCard(
                semanticLabel: 'Mission card',
                child: const Text('Mission'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Mission'), findsOneWidget);
      expect(find.bySemanticsLabel('Mission card'), findsOneWidget);

      semantics.dispose();
    });
  });

  group('v5.4.2 coachmark', () {
    testWidgets('shows once and hides after onSeen', (tester) async {
      final seen = <String>{};
      final seenIds = <String>[];

      await tester.pumpWidget(
        withStrings(MaterialApp(
          home: Scaffold(
            body: SizedBox.expand(
              child: CoachmarkHost(
                id: 'first-run',
                message: 'Tap here to start',
                enabled: true,
                seen: seen,
                onSeen: (id) {
                  seen.add(id);
                  seenIds.add(id);
                },
                child: const Center(child: Text('Content')),
              ),
            ),
          ),
        )),
      );

      expect(find.text('Tap here to start'), findsOneWidget);
      expect(find.text('Got it'), findsOneWidget);

      await tester.tap(find.text('Got it'));
      await tester.pump();

      expect(seenIds, <String>['first-run']);
      expect(seen, contains('first-run'));
      expect(find.text('Got it'), findsNothing);
      expect(find.text('Tap here to start'), findsNothing);
      expect(find.text('Content'), findsOneWidget);
    });

    testWidgets('stays hidden when disabled or already seen', (tester) async {
      await tester.pumpWidget(
        withStrings(MaterialApp(
          home: Scaffold(
            body: SizedBox.expand(
              child: CoachmarkHost(
                key: const ValueKey('seen'),
                id: 'first-run',
                message: 'Seen hint',
                enabled: true,
                seen: const <String>{'first-run'},
                onSeen: (_) => fail('onSeen must not fire for a seen id'),
                child: const Center(child: Text('Content')),
              ),
            ),
          ),
        )),
      );
      expect(find.text('Seen hint'), findsNothing);

      await tester.pumpWidget(
        withStrings(MaterialApp(
          home: Scaffold(
            body: SizedBox.expand(
              child: CoachmarkHost(
                key: const ValueKey('disabled'),
                id: 'other',
                message: 'Disabled hint',
                enabled: false,
                seen: const <String>{},
                onSeen: (_) => fail('onSeen must not fire when disabled'),
                child: const Center(child: Text('Content')),
              ),
            ),
          ),
        )),
      );
      expect(find.text('Disabled hint'), findsNothing);
    });
  });
}
