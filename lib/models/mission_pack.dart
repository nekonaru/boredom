/// A curated set of missions the user can roll as a group.
///
/// Packs are static definitions. The ids in [missionIds] point at entries in
/// MissionCatalog; a mission may belong to at most one pack. English fields
/// are canonical and the *Id fields hold the Bahasa Indonesia translation.
class MissionPack {
  final String id;
  final String emoji;
  final String title;
  final String titleId;
  final String description;
  final String descriptionId;
  final List<String> missionIds;

  const MissionPack({
    required this.id,
    required this.emoji,
    required this.title,
    required this.titleId,
    required this.description,
    required this.descriptionId,
    required this.missionIds,
  });

  String titleFor(String code) => code == 'id' ? titleId : title;

  String descriptionFor(String code) =>
      code == 'id' ? descriptionId : description;
}
