/// One thing the owner wants to try someday.
///
/// A wish can be turned into a custom mission on demand, so the list is a
/// seed for the existing mission system, not a separate game.
class WishItem {
  final String id;
  final String text;
  final DateTime createdAt;

  const WishItem({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
  };

  /// Longest accepted wish. Kept short because a wish becomes a mission title.
  static const int maxLength = 120;

  /// Type-safe on purpose: a hostile backup with a number where a string
  /// belongs yields an empty field, and callers drop empty items, instead of
  /// rejecting the whole restore.
  factory WishItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final rawText = json['text'];
    final rawCreated = json['createdAt'];
    final text = rawText is String ? rawText.trim() : '';
    return WishItem(
      id: rawId is String ? rawId : '',
      text: text.length > maxLength ? text.substring(0, maxLength) : text,
      createdAt:
          DateTime.tryParse(rawCreated is String ? rawCreated : '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
