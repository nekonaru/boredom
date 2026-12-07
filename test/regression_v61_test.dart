import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/history_screen.dart';
import 'package:boredom/services/history_filter.dart';
import 'package:boredom/services/storage_service.dart';
import 'package:boredom/widgets/kit.dart';

/// v6.1: collapsible history filters, undo window persistence, coachmark
/// bookkeeping and the countdown label.
void main() {
  final s = AppStrings('en');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
  });

  group('v6.1 history filter disclosure', () {
    Future<void> pumpHistory(WidgetTester tester) async {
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
          child: const MaterialApp(home: Scaffold(body: HistoryScreen())),
        ),
      );
      await tester.pump();
    }

    testWidgets('filters start collapsed and expand on tap', (tester) async {
      await pumpHistory(tester);

      // The filter card sits below favorites in a lazy sliver.
      await tester.scrollUntilVisible(
        find.text(s.filterTitle),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(s.filterTitle), findsOneWidget);
      expect(find.text(s.historyRangeLabel(HistoryRange.today)), findsNothing);

      await tester.tap(find.text(s.filterTitle));
      await tester.pumpAndSettle();

      expect(
        find.text(s.historyRangeLabel(HistoryRange.today)),
        findsOneWidget,
      );
      expect(find.text(s.clearFilters), findsOneWidget);
    });
  });

  group('v6.1 undo window', () {
    test('setUndoMinutes persists and travels in the backup', () async {
      final p = BoredomProvider();
      await p.init();
      await p.setUndoMinutes(15);
      expect(p.undoWindow, const Duration(minutes: 15));

      final fresh = BoredomProvider();
      await fresh.init();
      expect(fresh.undoWindow, const Duration(minutes: 15));

      final backup = await p.exportBackup();
      final restored = BoredomProvider();
      await restored.init();
      expect(await restored.importBackup(backup), isTrue);
      expect(restored.undoWindow, const Duration(minutes: 15));
    });

    test('setUndoMinutes clamps to the allowed range', () async {
      final p = BoredomProvider();
      await p.init();
      await p.setUndoMinutes(999);
      expect(p.undoWindow, const Duration(minutes: 30));
      await p.setUndoMinutes(0);
      expect(p.undoWindow, const Duration(minutes: 1));
    });
  });

  group('v6.1 countdown label', () {
    test('formats minutes and seconds with a floor at zero', () {
      expect(AppKit.countdownLabel(const Duration(minutes: 4, seconds: 59)), '4:59');
      expect(AppKit.countdownLabel(const Duration(seconds: 9)), '0:09');
      expect(AppKit.countdownLabel(Duration.zero), '0:00');
      expect(AppKit.countdownLabel(const Duration(seconds: -5)), '0:00');
      expect(AppKit.countdownLabel(const Duration(days: 3)), '1440:00');
    });
  });

  group('v6.1 coachmark bookkeeping', () {
    test('seen ids are deduplicated and persisted', () async {
      final p = BoredomProvider();
      await p.init();
      expect(p.seenCoachmarks, isEmpty);

      await p.markCoachmarkSeen('packs');
      await p.markCoachmarkSeen('undo');
      await p.markCoachmarkSeen('packs');

      expect(p.seenCoachmarks, {'packs', 'undo'});

      final fresh = BoredomProvider();
      await fresh.init();
      expect(fresh.seenCoachmarks, {'packs', 'undo'});
    });
  });
}
