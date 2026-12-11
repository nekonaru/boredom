import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/home_screen.dart';
import 'package:boredom/services/storage_service.dart';
import 'package:boredom/widgets/daily_challenge_card.dart';
import 'package:boredom/widgets/kit.dart';
import 'package:boredom/widgets/v53_sections.dart';

/// v11.0: the calm zone layout.
void main() {
  final s = AppStrings('en');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
    await LanguageProvider.instance.setLocale(const Locale('en'));
  });

  testWidgets('a zone groups rows on one surface', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeProvider>.value(
        value: ThemeProvider.instance,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => AppKit.zone(
                context: context,
                title: 'Zone',
                children: const [
                  Text('one'),
                  Text('two'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('ZONE'), findsOneWidget);
    expect(find.text('one'), findsOneWidget);
    expect(find.text('two'), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);
  });

  testWidgets('home rows expand one at a time', (tester) async {
    final provider = BoredomProvider();
    await provider.init();
    provider.progress = provider.progress.copyWith(totalMissionsCompleted: 10);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<BoredomProvider>.value(value: provider),
          ChangeNotifierProvider<LanguageProvider>.value(
            value: LanguageProvider.instance,
          ),
          ChangeNotifierProvider<ThemeProvider>.value(
            value: ThemeProvider.instance,
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: HomeScreen())),
      ),
    );
    await tester.pump();

    // Zones start collapsed: the row label exists, its content does not.
    await tester.scrollUntilVisible(
      find.text(s.dailyChallengeRow),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(DailyChallengeCard), findsNothing);

    await tester.tap(find.text(s.dailyChallengeRow));
    await tester.pumpAndSettle();
    expect(find.byType(DailyChallengeCard), findsOneWidget);

    // Opening another row closes the first.
    await tester.ensureVisible(find.text(s.ritualTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.ritualTitle));
    await tester.pumpAndSettle();
    expect(find.byType(DailyChallengeCard), findsNothing);
    expect(find.byType(RitualCard), findsOneWidget);
  });
}
