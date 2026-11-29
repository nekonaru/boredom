/// One of the three challenges that rotate by ISO week.
class WeeklyChallenge {
  final String id;
  final String title;
  final String titleId;
  final String emoji;
  final int rewardXp;

  /// The [MissionCategory.name] this challenge counts towards.
  final String category;

  const WeeklyChallenge({
    required this.id,
    required this.title,
    required this.titleId,
    required this.emoji,
    required this.rewardXp,
    required this.category,
  });

  static const List<WeeklyChallenge> all = [
    WeeklyChallenge(
      id: 'wc_01',
      title: 'Seven Days Outside',
      titleId: 'Tujuh Hari di Luar',
      emoji: '🧭',
      rewardXp: 200,
      category: 'outdoor',
    ),
    WeeklyChallenge(
      id: 'wc_02',
      title: 'Creative Streak',
      titleId: 'Rentetan Kreatif',
      emoji: '🎨',
      rewardXp: 250,
      category: 'creative',
    ),
    WeeklyChallenge(
      id: 'wc_03',
      title: 'Mind Reset Week',
      titleId: 'Minggu Reset Pikiran',
      emoji: '🌱',
      rewardXp: 150,
      category: 'selfImprovement',
    ),
  ];

  /// ISO 8601 week number in the range 1 to 53.
  ///
  /// A week belongs to the year that contains its Thursday. Using UTC
  /// dates keeps the day count stable across daylight saving changes.
  static int weekNumber(DateTime date) {
    final thursday = DateTime.utc(date.year, date.month, date.day)
        .add(Duration(days: 4 - date.weekday));
    final weekYear = thursday.year;
    final januaryFourth = DateTime.utc(weekYear, 1, 4);
    final firstMonday =
        januaryFourth.subtract(Duration(days: januaryFourth.weekday - 1));
    return thursday.difference(firstMonday).inDays ~/ 7 + 1;
  }

  /// The challenge for the ISO week containing [date].
  ///
  /// Index selection is `weekNumber % 3`, so every day in one week gets the
  /// same challenge and the sequence repeats every three weeks.
  static WeeklyChallenge forDate(DateTime date) =>
      all[weekNumber(date) % all.length];
}
