import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/l10n/app_strings.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/providers/language_provider.dart';
import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/screens/collection_screen.dart';
import 'package:boredom/services/storage_service.dart';
import 'package:boredom/widgets/kit.dart';

/// v8.4: native polish and integration of existing features.
void main() {
  final s = AppStrings('en');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
    await LanguageProvider.instance.setLocale(const Locale('en'));
  });

  group('v8.4 text scaling', () {
    test('system and in-app scales multiply and stay clamped', () {
      expect(AppKit.effectiveTextScale(1.0, 1.0), 1.0);
      expect(AppKit.effectiveTextScale(1.5, 1.15), closeTo(1.725, 0.0001));
      // A huge system scale cannot push past what the layout supports.
      expect(AppKit.effectiveTextScale(3.0, 1.3), 2.0);
      // A tiny one cannot shrink text into unreadability.
      expect(AppKit.effectiveTextScale(0.5, 0.85), 0.85);
    });
  });

  group('v8.4 integration', () {
    testWidgets('the collection hosts the daily question', (tester) async {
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
          child: const MaterialApp(home: CollectionScreen()),
        ),
      );
      await tester.pump();
      // The collection is a lazy list, so scroll down to the prompt.
      await tester.scrollUntilVisible(
        find.text(s.dailyPromptTitle),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(s.dailyPromptTitle), findsOneWidget);
    });
  });
}
