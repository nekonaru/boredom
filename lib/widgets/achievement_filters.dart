import 'package:flutter/material.dart';

import '../models/achievement.dart';
import '../widgets/kit.dart';

/// Filter chips for the achievement grid. Labels are passed in by the caller
/// so this widget stays independent of a particular language or string table.
class AchievementFilters extends StatelessWidget {
  static const String filterAll = 'all';
  static const String filterUnlocked = 'unlocked';
  static const String filterLocked = 'locked';

  const AchievementFilters({
    super.key,
    required this.unlockedIds,
    required this.achievements,
    required this.onFilterChanged,
    required this.labelAll,
    required this.labelUnlocked,
    required this.labelLocked,
    this.selectedFilter = filterAll,
  });

  final Set<String> unlockedIds;
  final List<Achievement> achievements;
  final ValueChanged<String> onFilterChanged;
  final String labelAll;
  final String labelUnlocked;
  final String labelLocked;
  final String selectedFilter;

  /// Number of achievements that belong to the unlocked filter.
  int get unlockedCount =>
      achievements.where((a) => unlockedIds.contains(a.id)).length;

  /// Number of achievements that belong to the locked filter.
  int get lockedCount => achievements.length - unlockedCount;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppKit.sm,
      runSpacing: AppKit.sm,
      children: [
        AppKit.chip(
          context,
          label: labelAll,
          selected: selectedFilter == filterAll,
          onTap: () => onFilterChanged(filterAll),
        ),
        AppKit.chip(
          context,
          label: labelUnlocked,
          selected: selectedFilter == filterUnlocked,
          onTap: () => onFilterChanged(filterUnlocked),
        ),
        AppKit.chip(
          context,
          label: labelLocked,
          selected: selectedFilter == filterLocked,
          onTap: () => onFilterChanged(filterLocked),
        ),
      ],
    );
  }
}
