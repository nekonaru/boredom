import 'dart:convert';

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

/// v8.2: quiet hours and the backup age banner.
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

  group('v8.2 quiet hours', () {
    test('a window that wraps midnight is handled correctly', () async {
      final p = await makeProvider();
      expect(p.isQuietAt(23 * 60), isFalse); // disabled by default
      await p.setQuietHours(enabled: true, start: 22 * 60, end: 7 * 60);
      expect(p.isQuietAt(23 * 60), isTrue);
      expect(p.isQuietAt(6 * 60 + 59), isTrue);
      expect(p.isQuietAt(7 * 60), isFalse);
      expect(p.isQuietAt(12 * 60), isFalse);
      expect(p.isQuietAt(22 * 60), isTrue);
    });

    test('a same-day window does not wrap', () async {
      final p = await makeProvider();
      await p.setQuietHours(enabled: true, start: 9 * 60, end: 17 * 60);
      expect(p.isQuietAt(10 * 60), isTrue);
      expect(p.isQuietAt(8 * 60), isFalse);
      expect(p.isQuietAt(18 * 60), isFalse);
      // An equal start and end means no window at all.
      await p.setQuietHours(start: 10 * 60, end: 10 * 60);
      expect(p.isQuietAt(10 * 60), isFalse);
    });

    test('values are clamped, persisted and carried in the backup', () async {
      final p = await makeProvider();
      await p.setQuietHours(enabled: true, start: -50, end: 99999);
      expect(p.quietStart, 0);
      expect(p.quietEnd, 1439);

      await p.setQuietHours(start: 21 * 60, end: 6 * 60);
      final fresh = await makeProvider();
      expect(fresh.quietEnabled, isTrue);
      expect(fresh.quietStart, 21 * 60);
      expect(fresh.quietEnd, 6 * 60);

      final backup = await p.exportBackup();
      final restored = await makeProvider();
      expect(await restored.importBackup(backup), isTrue);
      expect(restored.quietStart, 21 * 60);
      expect(restored.quietEnd, 6 * 60);
    });
  });

  group('v8.2 hostile types', () {
    test('a backup with wrong-typed numeric settings still imports', () async {
      final p = await makeProvider();
      final data =
          jsonDecode(await p.exportBackup()) as Map<String, dynamic>;
      final rm = data['reminder'] as Map<String, dynamic>;
      rm['hour'] = 'evening';
      rm['quietStart'] = 'late';
      rm['quietEnd'] = <String>[];
      final settings = data['settings'] as Map<String, dynamic>;
      settings['undoMinutes'] = 'five';

      final restored = await makeProvider();
      expect(await restored.importBackup(jsonEncode(data)), isTrue);
      // Wrong types fall back to the defaults instead of throwing halfway.
      expect(restored.reminderHour, 19);
      expect(restored.quietStart, 22 * 60);
      expect(restored.quietEnd, 7 * 60);
    });
  });

  group('v8.2 backup age', () {
    test('exporting records the time and it survives a reload', () async {
      final p = await makeProvider();
      expect(p.lastBackupAt, isNull);
      await p.exportBackup();
      expect(p.lastBackupAt, isNotNull);
      final fresh = await makeProvider();
      expect(fresh.lastBackupAt, isNotNull);
    });

    testWidgets('an old backup shows the banner on Home', (tester) async {
      final provider = await makeProvider();
      provider.lastBackupAt =
          DateTime.now().subtract(const Duration(days: 40));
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
      expect(find.text(s.backupAgeTitle(40)), findsOneWidget);
      expect(find.text(s.backupAgeAction), findsOneWidget);
    });

    testWidgets('a recent backup shows nothing', (tester) async {
      final provider = await makeProvider();
      provider.lastBackupAt =
          DateTime.now().subtract(const Duration(days: 3));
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
      expect(find.textContaining('Last backup'), findsNothing);
    });
  });
}
