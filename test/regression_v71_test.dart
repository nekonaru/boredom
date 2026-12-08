import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/models/user_progress.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/home_screen.dart';
import 'package:boredom/services/preference_memory.dart';
import 'package:boredom/services/storage_service.dart';

/// v7.1: meaning derived from the record.
void main() {
  final s = AppStrings('en');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
    await LanguageProvider.instance.setLocale(const Locale('en'));
  });

  CompletedMission row(
    String id, {
    MissionOutcome? outcome,
    String category = 'creative',
    int daysAgo = 1,
  }) =>
      CompletedMission(
        missionId: id,
        title: id,
        emoji: '🎯',
        categoryLabel: category,
        xpEarned: 10,
        completedAt:
            DateTime.now().subtract(Duration(days: daysAgo)),
        outcome: outcome,
      );

  group('v7.1 preference memory', () {
    test('a mission skipped twice sinks, once does not', () {
      final ids = PreferenceMemory.heavilySkippedIds([
        row('a', outcome: MissionOutcome.skipped),
        row('a', outcome: MissionOutcome.skipped),
        row('b', outcome: MissionOutcome.skipped),
        row('c', outcome: MissionOutcome.done),
      ]);
      expect(ids, {'a'});
    });

    test('summary stays silent below the minimum', () {
      final summary = PreferenceMemory.summarize([
        row('a', outcome: MissionOutcome.done),
        row('b', outcome: MissionOutcome.skipped),
      ]);
      expect(summary, isNull);
    });

    test('summary names a clearly leading category', () {
      final summary = PreferenceMemory.summarize([
        row('a', outcome: MissionOutcome.done, category: 'creative'),
        row('b', outcome: MissionOutcome.done, category: 'creative'),
        row('c', outcome: MissionOutcome.done, category: 'outdoor'),
        row('d', outcome: MissionOutcome.skipped, category: 'creative'),
      ]);
      expect(summary, isNotNull);
      expect(summary!.finished, 3);
      expect(summary.topCategory, 'creative');
    });

    test('summary reports the honest total when nothing dominates', () {
      final summary = PreferenceMemory.summarize([
        row('a', outcome: MissionOutcome.done, category: 'creative'),
        row('b', outcome: MissionOutcome.done, category: 'outdoor'),
        row('c', outcome: MissionOutcome.done, category: 'social'),
      ]);
      expect(summary!.finished, 3);
      expect(summary.topCategory, isNull);
    });
  });

  group('v7.1 micro reflection', () {
    Future<BoredomProvider> pumpHome(WidgetTester tester) async {
      final provider = BoredomProvider();
      await provider.init();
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
      return provider;
    }

    testWidgets('saving a reflection stores the note', (tester) async {
      final provider = await pumpHome(tester);
      await tester.tap(find.text(s.microHeroButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(s.microCheckinTired));
      await tester.pumpAndSettle();

      await tester.tap(find.text(s.microDone));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text(s.microReflectTitle), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'felt awake');
      await tester.tap(find.text(s.dialogSave));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(provider.journal.single.note, 'felt awake');
    });

    testWidgets('skipping the reflection writes nothing', (tester) async {
      final provider = await pumpHome(tester);
      await tester.tap(find.text(s.microHeroButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(s.microCheckinCurious));
      await tester.pumpAndSettle();

      await tester.tap(find.text(s.microDone));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text(s.microSkipReflect));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(provider.journal, isEmpty);
    });
  });

  group('v7.1 strings', () {
    test('English and Indonesian differ', () {
      final id = AppStrings('id');
      expect(s.memoryCategory('x'), isNot(id.memoryCategory('x')));
      expect(s.memoryFinished(3), isNot(id.memoryFinished(3)));
      expect(s.realThingsThisWeek(3), isNot(id.realThingsThisWeek(3)));
      expect(s.microReflectTitle, isNot(id.microReflectTitle));
    });
  });
}
