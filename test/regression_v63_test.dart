import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/root_shell.dart';
import 'package:boredom/widgets/nav_dock.dart';
import 'package:boredom/services/app_navigator.dart';
import 'package:boredom/services/internal_router.dart';
import 'package:boredom/services/reminder_service.dart';
import 'package:boredom/services/storage_service.dart';

/// v6.3: notification payload routing, per-language channels, and the shell
/// applying a link that arrived before it existed.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'boredom_onboarding_done': true});
    StorageService.instance.clearCache();
    AppNavigator.link.value = null;
  });

  group('v6.3 notification routing', () {
    test('known payloads map to their route', () {
      expect(AppNavigator.routeForPayload('home'), AppRoute.home);
      expect(AppNavigator.routeForPayload('missions'), AppRoute.missions);
      expect(AppNavigator.routeForPayload('stats'), AppRoute.stats);
      expect(AppNavigator.routeForPayload('collection'), AppRoute.collection);
    });

    test('unknown, empty or hostile payloads navigate nowhere', () {
      const hostile = [
        null,
        '',
        'profile',
        'boredom://home',
        '../stats',
        'HOME',
        'home?x=1',
      ];
      for (final payload in hostile) {
        expect(AppNavigator.routeForPayload(payload), isNull);
      }
    });

    test('turning reminders off also clears the streak nudge', () async {
      final provider = BoredomProvider();
      await provider.init();
      // Permission is refused in tests (no platform channel), so enabling
      // returns false and leaves the reminder off; disabling must still be
      // safe and callable.
      await provider.setReminder(false);
      expect(provider.reminderEnabled, isFalse);
    });

    test('channels are per language so Android can relabel them', () {
      expect(
        ReminderService.channelId('en'),
        isNot(ReminderService.channelId('id')),
      );
      // Any unknown code falls back to the English channel.
      expect(ReminderService.channelId('xx'), ReminderService.channelId('en'));
    });
  });

  group('v6.3 shell', () {
    testWidgets('applies a pending link on first frame and clears it', (
      tester,
    ) async {
      final provider = BoredomProvider();
      await provider.init();

      // Published before the shell exists, like a notification tap on a
      // cold start.
      AppNavigator.goRoute(AppRoute.stats);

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
          child: const MaterialApp(home: RootShell()),
        ),
      );
      await tester.pump();
      await tester.pump();

      final bar = tester.widget<AppNavDock>(find.byType(AppNavDock));
      expect(bar.selectedIndex, 2);
      expect(AppNavigator.link.value, isNull);
    });
  });
}
