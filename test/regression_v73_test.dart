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
import 'package:boredom/widgets/kit.dart';

/// v7.3: tablet width and the accessible signature hero.
void main() {
  final s = AppStrings('en');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
    await LanguageProvider.instance.setLocale(const Locale('en'));
  });

  Future<void> pumpHome(WidgetTester tester) async {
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
  }

  testWidgets('content stays a readable column on a wide screen',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpHome(tester);

    final width = tester
        .getSize(find.byType(SingleChildScrollView).first)
        .width;
    expect(width, lessThanOrEqualTo(AppKit.contentMaxWidth));
  });

  testWidgets('the hero orb is an accessible button', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpHome(tester);

    // The orb and the CTA carry distinct labels, each exactly once.
    expect(find.bySemanticsLabel(s.microHeroTitle), findsOneWidget);
    expect(find.bySemanticsLabel(s.microHeroButton), findsOneWidget);
    expect(find.text(s.microHeroTitle), findsOneWidget);
    expect(find.text(s.microHeroSubtitle), findsOneWidget);

    semantics.dispose();
  });
}
