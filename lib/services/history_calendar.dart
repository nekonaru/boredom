import '../models/user_progress.dart';

/// Pure day counts behind the history calendar view.
class HistoryCalendar {
  const HistoryCalendar._();

  /// Midnight on the first day of the month containing [date].
  static DateTime monthStart(DateTime date) => DateTime(date.year, date.month);

  /// Non-skipped completions per calendar day in the month of [month].
  ///
  /// Rows with a null outcome predate outcome tracking and still count as
  /// completions. Skipped rows do not count. Keys are day midnights, sorted
  /// ascending. [code] is the active language code and is accepted for API
  /// symmetry because day counts do not depend on the language.
  static Map<DateTime, int> countsFor(
    List<CompletedMission> entries,
    DateTime month, {
    String code = 'en',
  }) {
    final start = monthStart(month);
    final end = DateTime(start.year, start.month + 1, 1);
    final counts = <DateTime, int>{};

    for (final entry in entries) {
      if (entry.outcome == MissionOutcome.skipped) continue;
      final day = DateTime(
        entry.completedAt.year,
        entry.completedAt.month,
        entry.completedAt.day,
      );
      if (day.isBefore(start) || !day.isBefore(end)) continue;
      counts[day] = (counts[day] ?? 0) + 1;
    }

    final days = counts.keys.toList()..sort();
    return {for (final day in days) day: counts[day]!};
  }
}
