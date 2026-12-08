import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/main.dart';
import 'package:boredom/services/storage_service.dart';

void main() {
  testWidgets('Boredom app boots without crashing', (WidgetTester tester) async {
    // Mock SharedPreferences so StorageService never touches the real
    // platform channel, which does not exist in the test environment.
    // Onboarding is marked done so the test lands straight on Home.
    SharedPreferences.setMockInitialValues({
      'boredom_onboarding_done': true,
    });
    StorageService.instance.clearCache();

    await tester.pumpWidget(const BoredomApp());

    // First render: still waiting for progress to load from storage (see
    // _AppGate in main.dart), so the loading skeleton shows first.
    expect(find.byType(ShaderMask), findsWidgets);

    // Give init() (SharedPreferences reads) time to finish. Deliberately
    // not pumpAndSettle(): the skeleton shimmer has an infinite animation
    // that would never let pumpAndSettle() complete.
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('YOU ARE BORED.'), findsOneWidget);
  });

  testWidgets('Onboarding shows on fresh installs', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();

    await tester.pumpWidget(const BoredomApp());
    await tester.pump(const Duration(seconds: 1));

    expect(
      find.text('Turn 60 bored seconds into something real'),
      findsOneWidget,
    );
  });
}
