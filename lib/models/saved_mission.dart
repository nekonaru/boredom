/// One mission parked in the inbox, saved for later instead of rolled now.
class SavedMission {
  final String missionId;
  final DateTime savedAt;

  /// Deck this saved mission belongs to. An empty id means the General
  /// deck, which keeps saves written before decks existed in the same
  /// place as new ones.
  final String deckId;

  /// Position of this entry inside its deck.
  final int order;

  const SavedMission({
    required this.missionId,
    required this.savedAt,
    this.deckId = '',
    this.order = 0,
  });

  Map<String, dynamic> toJson() => {
        'missionId': missionId,
        'savedAt': savedAt.toIso8601String(),
        'deckId': deckId,
        'order': order,
      };

  factory SavedMission.fromJson(Map<String, dynamic> json) => SavedMission(
        missionId: json['missionId'] as String,
        savedAt: DateTime.parse(json['savedAt'] as String),
        deckId: json['deckId'] as String? ?? '',
        order: json['order'] as int? ?? 0,
      );
}
