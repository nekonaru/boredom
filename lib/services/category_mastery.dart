/// Pure thresholds for per-category mastery levels.
class CategoryMastery {
  const CategoryMastery._();

  static const int maxLevel = 5;

  /// Completion counts needed to reach level 1 through level 5.
  static const List<int> thresholds = [0, 5, 15, 30, 60];

  /// Level reached after [completedCount] completions in one category.
  ///
  /// Counts below zero still map to level 1 and counts beyond the last
  /// threshold stay at level 5.
  static int levelFor(int completedCount) {
    var level = 1;
    for (final target in thresholds.skip(1)) {
      if (completedCount >= target) level++;
    }
    return level;
  }

  /// Next completion count that raises the level, or null at [maxLevel].
  static int? nextTarget(int level) {
    if (level >= maxLevel) return null;
    if (level < 1) return thresholds[1];
    return thresholds[level];
  }
}
