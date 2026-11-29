import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/models/achievement.dart';
import 'package:boredom/models/journal_entry.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/services/storage_service.dart';
import 'package:boredom/widgets/achievement_filters.dart';
import 'package:boredom/widgets/import_preview.dart';
import 'package:boredom/widgets/journal_sheet.dart';
import 'package:boredom/widgets/streak_calendar_month.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
  });

  Future<void> pumpWithProviders(
    WidgetTester tester,
    BoredomProvider provider,
    Widget child,
  ) async {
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
        child: MaterialApp(home: Scaffold(body: child)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('v5.3.2 journal sheet', () {
    testWidgets('lists entries newest first with mood labels', (tester) async {
      final provider = BoredomProvider()
        ..journal = [
          JournalEntry(
            missionId: 'old',
            note: 'Old note',
            mood: JournalMood.meh,
            writtenAt: DateTime(2024, 1, 1),
          ),
          JournalEntry(
            missionId: 'new',
            note: 'Fresh note',
            mood: JournalMood.great,
            writtenAt: DateTime(2025, 1, 1),
          ),
        ];
      await pumpWithProviders(
        tester,
        provider,
        const _JournalOpener(),
      );

      await tester.tap(find.text('Open journal'));
      await tester.pump(const Duration(milliseconds: 500));

      final s = AppStrings('en');
      expect(find.text(s.journalTitle), findsWidgets);
      expect(find.text('Fresh note'), findsOneWidget);
      expect(find.text('Old note'), findsOneWidget);
      expect(find.text(s.journalMoodGreat), findsOneWidget);
      expect(find.text(s.journalMoodMeh), findsOneWidget);
      final notes = tester
          .widgetList<Text>(find.textContaining('note'))
          .map((w) => w.data)
          .toList();
      expect(notes.indexOf('Fresh note'), lessThan(notes.indexOf('Old note')));
    });

    testWidgets('shows the empty state when there is no journal', (tester) async {
      await pumpWithProviders(
        tester,
        BoredomProvider(),
        const _JournalOpener(),
      );

      await tester.tap(find.text('Open journal'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('📓'), findsOneWidget);
      expect(find.text(AppStrings('en').journalHint), findsOneWidget);
    });
  });

  group('v5.3.2 achievement filters', () {
    testWidgets('renders all three chips and reports the chosen filter',
        (tester) async {
      const achievements = [
        Achievement(
          id: 'a1',
          title: 'First',
          description: '',
          emoji: '',
          metric: AchievementMetric.totalMissions,
          target: 1,
        ),
        Achievement(
          id: 'a2',
          title: 'Second',
          description: '',
          emoji: '',
          metric: AchievementMetric.totalMissions,
          target: 2,
        ),
      ];
      String? selected;
      await pumpWithProviders(
        tester,
        BoredomProvider(),
        AchievementFilters(
          unlockedIds: const {'a1'},
          achievements: achievements,
          onFilterChanged: (value) => selected = value,
          labelAll: 'Semua',
          labelUnlocked: 'Terbuka',
          labelLocked: 'Terkunci',
        ),
      );

      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Terbuka'), findsOneWidget);
      expect(find.text('Terkunci'), findsOneWidget);

      await tester.tap(find.text('Terbuka'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(selected, AchievementFilters.filterUnlocked);

      await tester.tap(find.text('Terkunci'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(selected, AchievementFilters.filterLocked);
    });
  });

  group('v5.3.2 import preview', () {
    testWidgets('confirm returns true', (tester) async {
      bool? result;
      await pumpWithProviders(
        tester,
        BoredomProvider(),
        _ImportOpener(onResult: (value) => result = value),
      );

      await tester.tap(find.text('Preview import'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Import 2 entries?'), findsOneWidget);

      final l10n = MaterialLocalizations.of(
        tester.element(find.byType(_ImportOpener)),
      );
      await tester.tap(find.text(l10n.okButtonLabel));
      await tester.pump(const Duration(milliseconds: 400));
      expect(result, isTrue);
    });

    testWidgets('cancel returns false', (tester) async {
      bool? result;
      await pumpWithProviders(
        tester,
        BoredomProvider(),
        _ImportOpener(onResult: (value) => result = value),
      );

      await tester.tap(find.text('Preview import'));
      await tester.pump(const Duration(milliseconds: 400));
      final l10n = MaterialLocalizations.of(
        tester.element(find.byType(_ImportOpener)),
      );
      await tester.tap(find.text(l10n.cancelButtonLabel));
      await tester.pump(const Duration(milliseconds: 400));
      expect(result, isFalse);
    });
  });

  group('v5.3.2 streak calendar month', () {
    testWidgets('draws a seven column grid and highlights counted days',
        (tester) async {
      await pumpWithProviders(
        tester,
        BoredomProvider(),
        StreakCalendarMonth(
          month: DateTime(2025, 3),
          counts: {DateTime(2025, 3, 3, 9, 30): 2},
        ),
      );

      final grid = tester.widget<GridView>(find.byType(GridView));
      expect(
        grid.gridDelegate,
        isA<SliverGridDelegateWithFixedCrossAxisCount>()
            .having((d) => d.crossAxisCount, 'crossAxisCount', 7),
      );
      expect(find.text('31'), findsOneWidget);
      bool hasDayLabel(String label) => find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.label == label,
          ).evaluate().isNotEmpty;
      expect(hasDayLabel('Day 3, 2 completions'), isTrue);
      expect(hasDayLabel('Day 4'), isTrue);

      final element = tester.element(find.byType(StreakCalendarMonth));
      final pal = ThemeProvider.instance
          .paletteFor(MediaQuery.of(element).platformBrightness);
      final highlighted = tester.widgetList<Container>(find.byType(Container))
          .where(
            (w) =>
                w.decoration is BoxDecoration &&
                (w.decoration! as BoxDecoration).color ==
                    pal.accent.withValues(alpha: 0.22),
          );
      expect(highlighted, isNotEmpty);
      final accentDots =
          tester.widgetList<Container>(find.byType(Container)).where(
                (w) =>
                    w.decoration is BoxDecoration &&
                    (w.decoration! as BoxDecoration).color == pal.accent,
              );
      expect(accentDots, isNotEmpty);
    });
  });
}

class _JournalOpener extends StatelessWidget {
  const _JournalOpener();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () => showJournalSheet(context),
        child: const Text('Open journal'),
      ),
    );
  }
}

class _ImportOpener extends StatelessWidget {
  const _ImportOpener({required this.onResult});

  final ValueChanged<bool> onResult;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () async => onResult(
          await showImportPreview(context, 'Import 2 entries?'),
        ),
        child: const Text('Preview import'),
      ),
    );
  }
}
