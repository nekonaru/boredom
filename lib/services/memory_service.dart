import '../models/journal_entry.dart';
import '../models/user_progress.dart';

/// A memorable day from the past, grouped by how long ago it was.
class MemoryHit {
  final int daysAgo;
  final List<CompletedMission> entries;

  const MemoryHit({required this.daysAgo, required this.entries});
}

/// Read-only memories and moods derived from the record.
///
/// Everything here is recomputed from history and the journal, so an old
/// save gains it instantly and nothing can desync.
class MemoryService {
  MemoryService._();

  static const List<int> milestones = [7, 30, 365];

  /// Completions from the same calendar day 7, 30 or 365 days ago.
  /// Empty when nothing memorable happened.
  static List<MemoryHit> onThisDay(
    List<CompletedMission> history,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final hits = <MemoryHit>[];
    for (final days in milestones) {
      final target = today.subtract(Duration(days: days));
      final entries = history.where((e) {
        final day = DateTime(
          e.completedAt.year,
          e.completedAt.month,
          e.completedAt.day,
        );
        return day == target;
      }).toList();
      if (entries.isNotEmpty) {
        hits.add(MemoryHit(daysAgo: days, entries: entries));
      }
    }
    return hits;
  }

  /// Category that most often earned a great mood in the journal, or null
  /// below [minimum] pieces of evidence. Never guesses from one entry.
  static String? bestCategory(
    List<CompletedMission> history,
    List<JournalEntry> journal, {
    int minimum = 2,
  }) {
    final moodByMission = {for (final e in journal) e.missionId: e.mood};
    final counts = <String, int>{};
    for (final entry in history) {
      if (moodByMission[entry.missionId] == JournalMood.great) {
        counts[entry.categoryLabel] = (counts[entry.categoryLabel] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return null;
    final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    if (top.value < minimum) return null;
    return top.key;
  }

  /// Busiest calendar day, or null with no history.
  static DateTime? busiestDay(List<CompletedMission> history) {
    if (history.isEmpty) return null;
    final counts = <DateTime, int>{};
    for (final entry in history) {
      final day = DateTime(
        entry.completedAt.year,
        entry.completedAt.month,
        entry.completedAt.day,
      );
      counts[day] = (counts[day] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  /// Hour of day with the most completions, or null below five rows so a
  /// coincidence is not reported as a pattern.
  static int? bestHour(List<CompletedMission> history, {int minimum = 5}) {
    if (history.length < minimum) return null;
    final counts = <int, int>{};
    for (final entry in history) {
      counts[entry.completedAt.hour] =
          (counts[entry.completedAt.hour] ?? 0) + 1;
    }
    final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    // A flat spread is not a peak.
    if (top.value * 3 < history.length) return null;
    return top.key;
  }
}
