import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/widgets/kit.dart';

/// v11.1: the shared disclosure that makes long screens calm.
void main() {
  Widget wrap(Widget child) => ChangeNotifierProvider<ThemeProvider>.value(
        value: ThemeProvider.instance,
        child: MaterialApp(home: Scaffold(body: child)),
      );

  testWidgets('starts closed, expands, and closes again', (tester) async {
    await tester.pumpWidget(
      wrap(
        const AppDisclosure(
          title: 'More',
          icon: Icons.more_horiz,
          children: [Text('hidden content')],
        ),
      ),
    );
    expect(find.text('More'), findsOneWidget);
    expect(find.text('hidden content'), findsNothing);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('hidden content'), findsOneWidget);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('hidden content'), findsNothing);
  });

  testWidgets('can start open', (tester) async {
    await tester.pumpWidget(
      wrap(
        const AppDisclosure(
          title: 'Open',
          icon: Icons.expand_more,
          initiallyOpen: true,
          children: [Text('visible content')],
        ),
      ),
    );
    expect(find.text('visible content'), findsOneWidget);
  });
}
