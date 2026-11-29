import '../models/mission_pack.dart';

/// Static catalog of curated mission packs.
/// Each pack points at three missions in MissionCatalog by id.
class MissionPackCatalog {
  static const List<MissionPack> all = [
    MissionPack(
      id: 'pack_focus',
      emoji: '🎯',
      title: 'Deep Focus',
      titleId: 'Fokus Mendalam',
      description: 'Short drills that clear the noise and get one thing done.',
      descriptionId: 'Latihan singkat untuk membersihkan pikiran dan menyelesaikan satu hal.',
      missionIds: ['focus_01', 'focus_02', 'focus_03'],
    ),
    MissionPack(
      id: 'pack_calm',
      emoji: '🌿',
      title: 'Slow Down',
      titleId: 'Melambat',
      description: 'Gentle resets for a tired mind and a busy day.',
      descriptionId: 'Langkah lembut untuk pikiran lelah dan hari yang padat.',
      missionIds: ['calm_01', 'calm_02', 'calm_03'],
    ),
    MissionPack(
      id: 'pack_curiosity',
      emoji: '🔎',
      title: 'Curious Mind',
      titleId: 'Rasa Penasaran',
      description: 'Small questions that lead somewhere interesting.',
      descriptionId: 'Pertanyaan kecil yang membawa ke tempat menarik.',
      missionIds: ['curiosity_01', 'curiosity_02', 'curiosity_03'],
    ),
    MissionPack(
      id: 'pack_connection',
      emoji: '💬',
      title: 'Real Connection',
      titleId: 'Koneksi Nyata',
      description: 'Tiny messages that make another person feel seen.',
      descriptionId: 'Pesan kecil yang membuat orang lain merasa diperhatikan.',
      missionIds: ['connection_01', 'connection_02', 'connection_03'],
    ),
  ];

  static MissionPack? byId(String id) {
    for (final pack in all) {
      if (pack.id == id) return pack;
    }
    return null;
  }
}
