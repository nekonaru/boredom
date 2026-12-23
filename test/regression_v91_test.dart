import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/root_shell.dart';
import 'package:boredom/widgets/nav_dock.dart';
import 'package:boredom/services/day_clock.dart';
import 'package:boredom/services/storage_service.dart';

/// v9.1: one day clock for the app and a shell that survives process death.
void main() {
  group('v9.1 day clock', () {
    tearDown(() => DayClock.instance.now = DateTime.now);

    test('dayStamp is stable inside a day and changes across one', () {
      final clock = DayClock.instance;
      clock.now = () => DateTime(2026, 12, 11, 9);
      clock.refresh();
      final first = clock.dayStamp;
      var notified = 0;
      void listener() => notified++;
      clock.addListener(listener);

      // Same day, different hour: no rebuild needed.
      clock.now = () => DateTime(2026, 12, 11, 23, 59);
      clock.refresh();
      expect(clock.dayStamp, first);
      expect(notified, 0);

      // A new day notifies exactly once.
      clock.now = () => DateTime(2026, 12, 12, 0, 1);
      clock.refresh();
      expect(clock.dayStamp, isNot(first));
      expect(notified, 1);
      clock.removeListener(listener);
    });
  });

  group('v9.1 restoration', () {
    testWidgets('the selected tab survives a process restart', (tester) async {
      SharedPreferences.setMockInitialValues({'boredom_onboarding_done': true});
      StorageService.instance.clearCache();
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
          child: const MaterialApp(
            restorationScopeId: 'test',
            home: RootShell(),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.bar_chart_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        tester.widget<AppNavDock>(find.byType(AppNavDock)).selectedIndex,
        2,
      );

      await tester.restartAndRestore();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        tester.widget<AppNavDock>(find.byType(AppNavDock)).selectedIndex,
        2,
      );
    });
  });
}
