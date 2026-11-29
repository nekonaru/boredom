import '../models/user_progress.dart';

/// Pure rules for the once-per-day first mission bonus.
///
/// Nothing here writes to [UserProgress] or to storage. The caller decides
/// when to award the bonus and persists the change itself.
class DailyRitual {
  const DailyRitual._();

  /// XP granted for the first mission of a calendar day.
  static const int bonusXp = 10;

  /// True when the last recorded completion falls on the same calendar day
  /// as [now]. Only year, month and day are compared, so a completion at
  /// 23:59 still counts for the whole following morning.
  ///
  /// A missing date means the player has never completed a mission.
  static bool firstMissionDoneToday(UserProgress progress, DateTime now) {
    final last = progress.lastCompletedDate;
    if (last == null) return false;
    return last.year == now.year &&
        last.month == now.month &&
        last.day == now.day;
  }

  /// Bonus earned today, or zero while the ritual is still pending.
  static int bonusXpFor(UserProgress progress, DateTime now) =>
      firstMissionDoneToday(progress, now) ? bonusXp : 0;
}
