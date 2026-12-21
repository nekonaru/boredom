import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/widgets/kit.dart';

/// v11.9: decorative emoji are excluded from the semantics tree.
void main() {
  testWidgets('empty state announces the text, not the emoji', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<LanguageProvider>.value(
            value: LanguageProvider.instance,
          ),
          ChangeNotifierProvider<ThemeProvider>.value(
            value: ThemeProvider.instance,
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => AppKit.emptyState(
                context,
                emoji: '🎯',
                title: 'Nothing here',
                subtitle: 'Try another filter',
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.bySemanticsLabel('🎯'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Nothing here')), findsOneWidget);

    semantics.dispose();
  });
}
