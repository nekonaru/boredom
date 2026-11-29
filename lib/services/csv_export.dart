import '../models/user_progress.dart';

/// Pure CSV writer for the history export.
class CsvExport {
  const CsvExport._();

  static const String header = 'id,title,category,outcome,xp,completedAt';

  /// Quotes [value] using RFC4180 rules.
  ///
  /// A field is wrapped in double quotes when it contains a comma, a double
  /// quote, a carriage return or a line feed. Embedded quotes are doubled.
  static String escape(String value) {
    // Spreadsheet apps evaluate a leading =, +, - or @ as a formula. Mission
    // titles can be user written or come from an imported backup, so a plain
    // RFC4180 quote is not enough: neutralize the first character.
    var safe = value;
    if (safe.isNotEmpty && '=+-@'.contains(safe[0])) {
      safe = "'$safe";
    }
    final needsQuotes = safe.contains(',') ||
        safe.contains('"') ||
        safe.contains('\r') ||
        safe.contains('\n');
    if (!needsQuotes) return safe;
    return '"${safe.replaceAll('"', '""')}"';
  }

  /// Builds one CSV document from [entries], header first, one row per entry.
  ///
  /// Rows end with a line feed. An entry with no recorded outcome is written
  /// as `untracked`. [code] is the active language code and is accepted for
  /// API symmetry because the stored values are exported verbatim.
  static String buildCsv(
    List<CompletedMission> entries, {
    String code = 'en',
  }) {
    final buffer = StringBuffer(header)..writeln();
    for (final entry in entries) {
      buffer.writeln([
        escape(entry.missionId),
        escape(entry.title),
        escape(entry.categoryLabel),
        escape(entry.outcome?.name ?? 'untracked'),
        escape(entry.xpEarned.toString()),
        escape(entry.completedAt.toIso8601String()),
      ].join(','));
    }
    return buffer.toString();
  }
}
