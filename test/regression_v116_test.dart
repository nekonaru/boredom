import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/widgets/activity_heatmap.dart';
import 'package:boredom/widgets/category_radar.dart';

/// v11.6: painted charts are also available as text.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LanguageProvider.instance.setLocale(const Locale('en'));
  });
  tearDown(() => LanguageProvider.instance.setLocale(const Locale('en')));

  testWidgets('the radar states its shape for screen readers', (tester) async {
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
        child: const MaterialApp(
          home: Scaffold(
            body: CategoryRadar(counts: {'creative': 5, 'outdoor': 3}),
          ),
        ),
      ),
    );
    expect(
      find.bySemanticsLabel(RegExp('Category shape: .*creative 5')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('the heatmap summary follows the language', (tester) async {
    await LanguageProvider.instance.setLocale(const Locale('id'));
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
        child: const MaterialApp(
          home: Scaffold(body: ActivityHeatmap(counts: {})),
        ),
      ),
    );
    expect(find.text(AppStrings('id').heatmapYearSummary), findsOneWidget);
  });
}
