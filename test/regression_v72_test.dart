import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/home_screen.dart';
import 'package:boredom/services/reminder_service.dart';
import 'package:boredom/services/storage_service.dart';

/// v7.2: identity, resume, time aware reminders and the shareable week.
void main() {
  final s = AppStrings('en');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
    await LanguageProvider.instance.setLocale(const Locale('en'));
  });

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

  group('v7.2 identity', () {
    testWidgets('rank line shows the current tier and the distance', (
      tester,
    ) async {
      final provider = await pumpHome(tester);
      provider.progress = provider.progress.copyWith(totalXp: 600);
      // Direct field writes do not notify, so nudge the UI with a real setter.
      provider.setHistoryQuery('x');
      await tester.pump();

      expect(find.text('Silver'), findsOneWidget);
      // Rank progress is still stated, just more compactly.
      expect(find.textContaining('XP to the next rank'), findsOneWidget);
      // The identity row carries streak and completion counts compactly.
      expect(find.byIcon(Icons.local_fire_department_outlined), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('an active mission can be resumed from Home', (tester) async {
      final provider = await pumpHome(tester);
      provider.rollMission();
      await tester.pump();

      expect(find.text(s.resumeTitle), findsOneWidget);
      expect(find.text(s.resumeAction), findsOneWidget);

      await tester.tap(find.text(s.resumeAction));
      await tester.pumpAndSettle();
      // The mission sheet is open, so the accept button is present.
      expect(
        find.text(s.acceptBtn).evaluate().isNotEmpty ||
            find.text(s.finishBtn).evaluate().isNotEmpty,
        isTrue,
      );
    });
  });

  group('v7.2 reminder wording', () {
    test('each hour window gets its own line', () {
      final morning = ReminderService.bodyForHour(8);
      final afternoon = ReminderService.bodyForHour(13);
      final evening = ReminderService.bodyForHour(19);
      final night = ReminderService.bodyForHour(23);
      expect({morning, afternoon, evening, night}.length, 4);
      expect(night, ReminderService.bodyForHour(2));
      expect(ReminderService.bodyForHour(8, code: 'id'), isNot(morning));
    });
  });

  group('v7.2 shareable week', () {
    test('the summary text is localized and carries the numbers', () {
      final id = AppStrings('id');
      expect(s.weeklyShareText(3, 5, 120), contains('3'));
      expect(s.weeklyShareText(3, 5, 120), contains('120'));
      expect(
        s.weeklyShareText(3, 5, 120),
        isNot(id.weeklyShareText(3, 5, 120)),
      );
    });
  });
}
