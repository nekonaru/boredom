import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:boredom/models/mission.dart';
import 'package:boredom/services/mission_catalog.dart';
import 'package:boredom/services/mission_guide.dart';
import 'package:boredom/services/mission_pack_catalog.dart';
import 'package:boredom/services/mission_service.dart';
import 'package:boredom/services/storage_service.dart';

MissionFilter _filter({
  Mood mood = Mood.normal,
  TimeBudget time = TimeBudget.thirtyMin,
  LocationType location = LocationType.anywhere,
  EnergyLevel energy = EnergyLevel.medium,
}) =>
    MissionFilter(
      mood: mood,
      timeBudget: time,
      location: location,
      energy: energy,
    );

const List<MissionCategory> _newCategories = [
  MissionCategory.micro,
  MissionCategory.commute,
  MissionCategory.bedtime,
];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.instance.clearCache();
  });

  group('v5.2 catalog integrity', () {
    test('mission and pack ids stay unique after the additions', () {
      final missionIds = MissionCatalog.all.map((m) => m.id).toList();
      expect(missionIds.toSet().length, missionIds.length,
          reason: 'the mission catalog has a duplicate id');

      final packIds = MissionPackCatalog.all.map((p) => p.id).toList();
      expect(packIds.toSet().length, packIds.length,
          reason: 'the pack catalog has a duplicate id');

      final packMissionIds =
          MissionPackCatalog.all.expand((p) => p.missionIds).toList();
      expect(packMissionIds.toSet().length, packMissionIds.length,
          reason: 'a mission appears in more than one pack');
      for (final id in packMissionIds) {
        expect(missionIds.contains(id), isTrue,
            reason: 'pack mission $id is missing from the mission catalog');
      }
      expect(MissionPackCatalog.all.length, 4);
      expect(packMissionIds.length, 12);
    });

    test('each new category has a real Indonesian label', () {
      for (final category in MissionCategory.values) {
        expect(category.labelFor('en'), category.label);
        if (category == MissionCategory.chaos) continue;
        expect(category.labelFor('id'), isNot(category.label),
            reason: '${category.name} falls back to English');
      }
      for (final category in _newCategories) {
        expect(category.labelFor('id'), isNot(category.label));
      }
    });

    test('every new mission is complete and has guide steps', () {
      final newIds = <String>{
        ...MissionPackCatalog.all.expand((p) => p.missionIds),
        ...MissionCatalog.all
            .where((m) => _newCategories.contains(m.category))
            .map((m) => m.id),
      };
      expect(newIds.length, 21, reason: 'expected 12 pack and 9 category missions');

      final byPack = <String, String>{};
      for (final pack in MissionPackCatalog.all) {
        for (final id in pack.missionIds) {
          byPack[id] = pack.id;
        }
      }

      for (final id in newIds) {
        final mission = MissionCatalog.all.firstWhere((m) => m.id == id);
        expect(mission.title, isNotEmpty, reason: '$id has no English title');
        expect(mission.titleId, isNotNull, reason: '$id has no titleId');
        expect(mission.titleId, isNotEmpty, reason: '$id has an empty titleId');
        expect(mission.description, isNotEmpty, reason: '$id has no description');
        expect(mission.descriptionId, isNotNull,
            reason: '$id has no descriptionId');
        expect(mission.descriptionId, isNotEmpty,
            reason: '$id has an empty descriptionId');
        expect(mission.emoji, isNotEmpty, reason: '$id has no emoji');
        expect(mission.difficulty, inInclusiveRange(1, 5), reason: '$id difficulty');
        expect(mission.baseXp, greaterThan(0), reason: '$id baseXp');
        expect(mission.moods, isNotEmpty, reason: '$id has no moods');
        expect(mission.locations, isNotEmpty, reason: '$id has no locations');
        expect(mission.energyLevels, isNotEmpty, reason: '$id has no energy levels');
        expect(mission.chaosOnly, isFalse, reason: '$id is chaos only');
        expect(mission.months, isEmpty, reason: '$id is seasonal');
        expect(mission.titleFor('id'), isNot(mission.titleFor('en')),
            reason: '$id titleId is not translated');

        final expectedPack = byPack[id] ?? '';
        expect(mission.packId, expectedPack, reason: '$id has the wrong packId');

        final steps = MissionGuide.stepsFor(mission);
        expect(steps.length, greaterThanOrEqualTo(2),
            reason: '$id has too few guide steps');
        for (final step in steps) {
          expect(step.emoji, isNotEmpty, reason: '$id step has no emoji');
          expect(step.title, isNotEmpty, reason: '$id step has no English text');
          expect(step.titleId, isNotNull, reason: '$id step has no titleId');
          expect(step.titleId, isNotEmpty, reason: '$id step has an empty titleId');
          expect(step.titleId, isNot(step.title),
              reason: '$id step is not translated');
        }
      }

      expect(
        MissionCatalog.all.where((m) => m.locations.contains(LocationType.outside)).length,
        greaterThanOrEqualTo(2),
        reason: 'outdoor missions were lost',
      );
    });
  });

  group('MissionService.generate with a pack filter', () {
    test('a pack id only returns missions from that pack', () {
      for (final pack in MissionPackCatalog.all) {
        for (var i = 0; i < 50; i++) {
          final mission = MissionService.generate(_filter(), packIds: {pack.id});
          expect(pack.missionIds.contains(mission.id), isTrue,
              reason: '${pack.id} leaked ${mission.id}');
        }
      }
    });

    test('the pack filter holds under strict filters and relaxation', () {
      final pack = MissionPackCatalog.all.first;
      for (final mood in Mood.values) {
        for (final energy in EnergyLevel.values) {
          final mission = MissionService.generate(
            _filter(mood: mood, energy: energy, time: TimeBudget.fiveMin),
            packIds: {pack.id},
          );
          expect(pack.missionIds.contains(mission.id), isTrue);
        }
      }
    });

    test('chaos mode and muted categories still apply inside a pack', () {
      final pack = MissionPackCatalog.all.first;
      final allPackCategories = MissionCatalog.all
          .where((m) => pack.missionIds.contains(m.id))
          .map((m) => m.category.name)
          .toSet();
      for (var i = 0; i < 30; i++) {
        final mission = MissionService.generate(
          _filter(),
          chaosMode: true,
          excludeCategories: allPackCategories,
          packIds: {pack.id},
        );
        expect(pack.missionIds.contains(mission.id), isTrue);
        expect(mission.chaosOnly, isFalse);
      }
    });

    test('an unknown pack id falls back to the full catalog', () {
      final mission = MissionService.generate(_filter(), packIds: {'pack_none'});
      expect(MissionCatalog.all.contains(mission), isTrue);
    });
  });

  group('MissionService.generate with a difficulty filter', () {
    test('a positive difficulty narrows strict rolls', () {
      const filter = MissionFilter(
        mood: Mood.energetic,
        timeBudget: TimeBudget.oneHour,
        location: LocationType.home,
        energy: EnergyLevel.high,
        difficulty: 4,
      );
      for (var i = 0; i < 20; i++) {
        expect(MissionService.generate(filter).difficulty, 4);
      }
    });

    test('an impossible difficulty still relaxes to a mission', () {
      const filter = MissionFilter(
        mood: Mood.normal,
        timeBudget: TimeBudget.fiveMin,
        location: LocationType.anywhere,
        energy: EnergyLevel.low,
        difficulty: 5,
      );
      for (var i = 0; i < 20; i++) {
        expect(MissionCatalog.all.contains(MissionService.generate(filter)), isTrue);
      }
    });
  });

  group('existing filter behaviour is unchanged', () {
    test('the strictest combo still returns a catalog mission', () {
      for (final mood in Mood.values) {
        for (final energy in EnergyLevel.values) {
          final mission = MissionService.generate(
            _filter(mood: mood, energy: energy),
          );
          expect(MissionCatalog.all.contains(mission), isTrue);
        }
      }
    });

    test('chaos mode can return chaos-only missions', () {
      var sawChaos = false;
      for (var i = 0; i < 200; i++) {
        final mission = MissionService.generate(_filter(), chaosMode: true);
        if (mission.chaosOnly) {
          sawChaos = true;
          break;
        }
      }
      expect(sawChaos, isTrue);
    });

    test('normal mode never returns chaos-only missions', () {
      for (var i = 0; i < 200; i++) {
        final mission = MissionService.generate(_filter());
        expect(mission.chaosOnly, isFalse);
      }
    });

    test('the time budget is still respected', () {
      for (var i = 0; i < 100; i++) {
        final mission = MissionService.generate(
          _filter(time: TimeBudget.fiveMin),
        );
        expect(mission.maxTime.minutes, lessThanOrEqualTo(5));
      }
    });

    test('excluded ids are skipped when alternatives exist', () {
      final exclude = MissionCatalog.all
          .where((m) => !m.chaosOnly)
          .map((m) => m.id)
          .take(5)
          .toSet();
      for (var i = 0; i < 50; i++) {
        final mission = MissionService.generate(_filter(), excludeIds: exclude);
        expect(exclude.contains(mission.id), isFalse);
      }
    });

    test('a mission is still returned when everything is excluded', () {
      final exclude = MissionCatalog.all.map((m) => m.id).toSet();
      final mission = MissionService.generate(_filter(), excludeIds: exclude);
      expect(MissionCatalog.all.contains(mission), isTrue);
    });
  });
}
