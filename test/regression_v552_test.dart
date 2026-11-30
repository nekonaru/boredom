import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/services/app_navigator.dart';
import 'package:boredom/services/internal_router.dart';
import 'package:boredom/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
    AppNavigator.link.value = null;
  });

  test('collection tab preference persists and round trips through backup',
      () async {
    final p = BoredomProvider();
    await p.init();
    await p.setShowCollectionTab(true);

    final fresh = BoredomProvider();
    await fresh.init();
    expect(fresh.showCollectionTab, isTrue);

    final data = jsonDecode(await p.exportBackup()) as Map<String, dynamic>;
    final settings = data['settings'] as Map<String, dynamic>;
    expect(settings['showCollectionTab'], isTrue);

    final restored = BoredomProvider();
    await restored.init();
    expect(await restored.importBackup(jsonEncode(data)), isTrue);
    expect(restored.showCollectionTab, isTrue);
  });

  test('collection tab defaults to off for an old backup', () async {
    final p = BoredomProvider();
    await p.init();
    final data = jsonDecode(await p.exportBackup()) as Map<String, dynamic>;
    final settings = data['settings'] as Map<String, dynamic>;
    settings.remove('showCollectionTab');

    final fresh = BoredomProvider();
    await fresh.init();
    expect(await fresh.importBackup(jsonEncode(data)), isTrue);
    expect(fresh.showCollectionTab, isFalse);
  });

  test('navigator publishes safe links and ignores unsafe ones', () {
    AppNavigator.go('boredom://missions');
    expect(AppNavigator.link.value?.route, AppRoute.missions);

    AppNavigator.go('not-a-link');
    expect(AppNavigator.link.value?.route, AppRoute.missions);

    AppNavigator.goRoute(AppRoute.collection, argument: 'decks');
    expect(AppNavigator.link.value?.route, AppRoute.collection);
    expect(AppNavigator.link.value?.argument, 'decks');
  });
}
