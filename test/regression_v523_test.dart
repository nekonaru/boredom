import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/models/mission.dart';
import 'package:boredom/providers/boredom_provider.dart';
import 'package:boredom/services/mission_catalog.dart';
import 'package:boredom/services/mission_guide.dart';
import 'package:boredom/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
  });

  Future<BoredomProvider> fresh() async {
    final provider = BoredomProvider();
    await provider.init();
    return provider;
  }

  group('v5.2.3 reroll tokens', () {
    test('tokens extend the daily budget and cannot go negative', () async {
      final provider = await fresh();
      expect(provider.rerollsPerDay, 3);
      provider.progress = provider.progress.copyWith(rerollTokens: 2);
      expect(provider.rerollsPerDay, 5);
      expect(provider.rerollsLeft, 5);
      for (var i = 0; i < 5; i++) {
        expect(await provider.rerollMission(), isTrue);
      }
      expect(provider.rerollsLeft, 0);
      expect(await provider.rerollMission(), isFalse);
      expect(provider.progress.rerollsUsedToday, 5);
    });
  });

  group('v5.2.3 pack and category roll', () {
    test('category roll honours season and chaos gates', () async {
      final provider = await fresh();
      expect(
        await provider.rollFromCategory(MissionCategory.creative.name),
        isTrue,
      );
      final mission = provider.currentMission!.mission;
      expect(mission.category, MissionCategory.creative);
      expect(mission.chaosOnly, isFalse);
      expect(
        mission.months.isEmpty || mission.months.contains(DateTime.now().month),
        isTrue,
      );
    });

    test('new pack missions all have guides', () {
      for (final m in MissionCatalog.all.where((m) => m.packId.isNotEmpty)) {
        expect(MissionGuide.stepsFor(m).length, greaterThan(1));
      }
    });
  });

  group('v5.2.3 backup settings', () {
    test('haptics, onboarding and defaults survive a round trip', () async {
      final provider = await fresh();
      provider.hapticsEnabled = false;
      provider.onboardingDone = true;
      provider.defaultMood = Mood.curious;
      provider.defaultTime = TimeBudget.fiveMin;
      provider.defaultLocation = LocationType.home;
      provider.defaultEnergy = EnergyLevel.low;
      final backup = await provider.exportBackup();
      final restored = await fresh();
      expect(await restored.importBackup(backup), isTrue);
      expect(restored.hapticsEnabled, isFalse);
      expect(restored.onboardingDone, isTrue);
      expect(restored.defaultMood, Mood.curious);
      expect(restored.defaultTime, TimeBudget.fiveMin);
      expect(restored.defaultLocation, LocationType.home);
      expect(restored.defaultEnergy, EnergyLevel.low);
    });
  });
}
