import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/models/journal_entry.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/services/mission_catalog.dart';
import 'package:boredom/services/storage_service.dart';
import 'package:boredom/widgets/journal_sheet.dart';

void main() {
  final s = AppStrings('en');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
    await LanguageProvider.instance.setLocale(const Locale('en'));
  });

  Future<BoredomProvider> makeProvider() async {
    final provider = BoredomProvider();
    await provider.init();
    return provider;
  }

  Future<void> pumpSheet(WidgetTester tester, BoredomProvider provider) async {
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
        child: const MaterialApp(home: Scaffold(body: _JournalOpener())),
      ),
    );
    await tester.tap(find.byKey(const Key('openJournal')));
    await tester.pumpAndSettle();
  }

  testWidgets('entries show mission titles in newest first order',
      (tester) async {
    final provider = await makeProvider();
    final older = MissionCatalog.all[0];
    final fresh = MissionCatalog.all[1];
    await provider.writeJournal(older.id, 'Older note', JournalMood.meh);
    await provider.writeJournal(fresh.id, 'Fresh note', JournalMood.great);
    // writeJournal stamps entries with DateTime.now(), which can collide on
    // fast machines. Pin the dates so newest first is deterministic.
    provider.journal = [
      JournalEntry(
        missionId: older.id,
        note: 'Older note',
        mood: JournalMood.meh,
        writtenAt: DateTime(2024, 1, 1),
      ),
      JournalEntry(
        missionId: fresh.id,
        note: 'Fresh note',
        mood: JournalMood.great,
        writtenAt: DateTime(2025, 1, 1),
      ),
    ];

    await pumpSheet(tester, provider);

    expect(find.text(older.title), findsOneWidget);
    expect(find.text(fresh.title), findsOneWidget);
    expect(find.text('Older note'), findsOneWidget);
    expect(find.text('Fresh note'), findsOneWidget);
    expect(find.text(s.journalMoodGreat), findsWidgets);
    expect(find.text(s.journalMoodMeh), findsWidgets);
    expect(
      tester.getCenter(find.text('Fresh note')).dy,
      lessThan(tester.getCenter(find.text('Older note')).dy),
    );
  });

  testWidgets('search filters notes case insensitively', (tester) async {
    final provider = await makeProvider();
    final first = MissionCatalog.all[0];
    final second = MissionCatalog.all[1];
    await provider.writeJournal(first.id, 'Green garden', JournalMood.great);
    await provider.writeJournal(second.id, 'Blue ocean', JournalMood.okay);

    await pumpSheet(tester, provider);
    final search = find.byType(TextField).first;
    expect(
      tester.widget<TextField>(search).decoration?.hintText,
      s.journalSearchHint,
    );

    await tester.enterText(search, 'GREEN');
    await tester.pumpAndSettle();

    expect(find.text('Green garden'), findsOneWidget);
    expect(find.text('Blue ocean'), findsNothing);

    await tester.enterText(search, 'missing');
    await tester.pumpAndSettle();

    expect(find.text(s.journalEmptySearch), findsOneWidget);
    expect(find.text('Green garden'), findsNothing);
  });

  testWidgets('mood chips filter entries and all clears the filter',
      (tester) async {
    final provider = await makeProvider();
    final first = MissionCatalog.all[0];
    final second = MissionCatalog.all[1];
    await provider.writeJournal(first.id, 'Great note', JournalMood.great);
    await provider.writeJournal(second.id, 'Meh note', JournalMood.meh);

    await pumpSheet(tester, provider);

    await tester.tap(find.widgetWithText(ChoiceChip, s.journalMoodGreat));
    await tester.pumpAndSettle();

    expect(find.text('Great note'), findsOneWidget);
    expect(find.text('Meh note'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, s.journalFilterAll));
    await tester.pumpAndSettle();

    expect(find.text('Great note'), findsOneWidget);
    expect(find.text('Meh note'), findsOneWidget);
  });

  testWidgets('delete removes the entry after confirmation', (tester) async {
    final provider = await makeProvider();
    final mission = MissionCatalog.all.first;
    await provider.writeJournal(mission.id, 'To delete', JournalMood.okay);

    await pumpSheet(tester, provider);
    expect(find.text('To delete'), findsOneWidget);

    await tester.tap(find.byTooltip(s.journalDelete));
    await tester.pumpAndSettle();

    expect(find.text(s.journalDeleteTitle), findsOneWidget);
    expect(find.text(s.journalDeleteDesc), findsOneWidget);

    await tester.tap(find.text(s.dialogSave));
    await tester.pumpAndSettle();

    expect(provider.journal, isEmpty);
    expect(find.text('To delete'), findsNothing);
    expect(find.text(s.journalHint), findsOneWidget);
  });

  testWidgets('edit updates the note and keeps the mission id', (tester) async {
    final provider = await makeProvider();
    final mission = MissionCatalog.all.first;
    await provider.writeJournal(mission.id, 'Before note', JournalMood.okay);

    await pumpSheet(tester, provider);
    await tester.tap(find.byTooltip(s.journalEdit));
    await tester.pumpAndSettle();

    final editor = find.byKey(const Key('journalNoteField'));
    expect(
      tester.widget<TextField>(editor).controller?.text,
      'Before note',
    );

    await tester.enterText(editor, 'After note');
    await tester.tap(find.widgetWithText(ChoiceChip, s.journalMoodGreat).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.dialogSave));
    await tester.pumpAndSettle();

    expect(provider.journal, hasLength(1));
    expect(provider.journal.single.missionId, mission.id);
    expect(provider.journal.single.note, 'After note');
    expect(provider.journal.single.mood, JournalMood.great);
    expect(find.text('After note'), findsOneWidget);
  });
}

class _JournalOpener extends StatelessWidget {
  const _JournalOpener();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        key: const Key('openJournal'),
        onPressed: () => showJournalSheet(context),
        child: const Text('Open journal'),
      ),
    );
  }
}
