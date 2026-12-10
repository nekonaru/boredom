import '../models/user_progress.dart';

/// What actually worked for this user, derived from history.
///
/// Nothing here is persisted: every value is recomputed, so an old save
/// gains it instantly and it can never desync with the real record.
class PreferenceMemory {
  PreferenceMemory._();

  /// Mission ids that were skipped repeatedly. They sink to the bottom of
  /// the generator instead of being offered again and again.
  static Set<String> heavilySkippedIds(
    List<CompletedMission> history, {
    int threshold = 2,
  }) {
    final counts = <String, int>{};
    for (final entry in history) {
      if (entry.outcome == MissionOutcome.skipped) {
        counts[entry.missionId] = (counts[entry.missionId] ?? 0) + 1;
      }
    }
    return counts.entries
        .where((e) => e.value >= threshold)
        .map((e) => e.key)
        .toSet();
  }

  /// Mission ids whose latest difficulty rating was too hard. Only the most
  /// recent rating counts, so improving a mission brings it back.
  static Set<String> tooHardIds(List<CompletedMission> history) {
    // Oldest first so later rows overwrite earlier ones.
    final ordered = [...history]
      ..sort((a, b) => a.completedAt.compareTo(b.completedAt));
    final latest = <String, DifficultyFeedback>{};
    for (final entry in ordered) {
      final rating = entry.difficulty;
      if (rating != null) latest[entry.missionId] = rating;
    }
    return latest.entries
        .where((e) => e.value == DifficultyFeedback.tooHard)
        .map((e) => e.key)
        .toSet();
  }

  /// A short, honest summary of the record, or null below [minimum]
  /// non-skipped completions so the app never guesses from two data points.
  static PreferenceSummary? summarize(
    List<CompletedMission> history, {
    int minimum = 3,
  }) {
    final done = history
        .where((e) => e.outcome != MissionOutcome.skipped)
        .toList();
    if (done.length < minimum) return null;

    final byCategory = <String, int>{};
    for (final entry in done) {
      byCategory[entry.categoryLabel] =
          (byCategory[entry.categoryLabel] ?? 0) + 1;
    }
    final top = byCategory.entries.reduce((a, b) => a.value >= b.value ? a : b);

    // Only name a category when it clearly leads, otherwise just report the
    // honest total.
    return PreferenceSummary(
      finished: done.length,
      topCategory: top.value * 2 >= done.length ? top.key : null,
    );
  }
}

/// Plain data so the UI picks the localized wording.
class PreferenceSummary {
  final int finished;
  final String? topCategory;

  const PreferenceSummary({required this.finished, this.topCategory});
}
