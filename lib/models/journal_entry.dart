/// A short reflection written after a mission. Journal entries never affect
/// XP or statistics; they exist so a player can remember what a mission
/// actually felt like. Stored locally inside the backup like everything else.
enum JournalMood { great, okay, meh }

class JournalEntry {
  final String missionId;
  final String note;
  final JournalMood mood;
  final DateTime writtenAt;

  /// Free-form labels, capped and trimmed at parse time. Empty for entries
  /// written before tags existed.
  final List<String> tags;

  const JournalEntry({
    required this.missionId,
    required this.note,
    required this.mood,
    required this.writtenAt,
    this.tags = const [],
  });

  Map<String, dynamic> toJson() => {
    'missionId': missionId,
    'note': note,
    'mood': mood.name,
    'writtenAt': writtenAt.toIso8601String(),
    'tags': tags,
  };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    missionId: json['missionId'] as String? ?? '',
    note: json['note'] as String? ?? '',
    mood: JournalMood.values.firstWhere(
      (m) => m.name == json['mood'],
      orElse: () => JournalMood.okay,
    ),
    writtenAt:
        DateTime.tryParse(json['writtenAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
    tags: parseTags(json['tags']),
  );

  /// Bounded and type-safe: a hostile backup with a map or number where the
  /// tag list belongs yields no tags instead of rejecting the whole restore.
  static List<String> parseTags(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .map((e) => '$e'.trim().toLowerCase())
        .where((e) => e.isNotEmpty && e.length <= 24)
        .take(5)
        .toList();
  }
}
