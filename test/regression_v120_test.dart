import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/home_screen.dart';
import 'package:boredom/screens/root_shell.dart';
import 'package:boredom/services/storage_service.dart';
import 'package:boredom/widgets/nav_dock.dart';

/// v12: the redesign's shell contract. The custom dock replaces the stock
/// navigation bar, and switching tabs keeps each tab's state instead of
/// remounting the whole stack.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
  });

  Future<void> pumpShell(WidgetTester tester) async {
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
        child: const MaterialApp(home: RootShell()),
      ),
    );
    await tester.pump();
  }

  testWidgets('the dock replaces the stock navigation bar', (tester) async {
    await pumpShell(tester);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(AppNavDock), findsOneWidget);
  });

  testWidgets('switching tabs keeps each tab alive', (tester) async {
    await pumpShell(tester);
    final home = tester.state(find.byType(HomeScreen));
    // Visit Stats, then come back.
    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // A remount would build a brand new State here.
    expect(tester.state(find.byType(HomeScreen)), same(home));
  });
}
