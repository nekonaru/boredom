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

  factory WishItem.fromJson(Map<String, dynamic> json) => WishItem(
    id: json['id'] as String? ?? '',
    text: (json['text'] as String? ?? '').trim(),
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );
}
