// Deterministic 3x3 category bingo.
//
// Every cell is a category name from a fixed ordered seed list. The seed is
// rotated by the week number, so one week always produces the same card and
// a following week produces a different order. All methods are pure:
// marking a cell creates a new card and leaves the old one untouched.

DateTime _mondayOf(DateTime date) {
  final midnight = DateTime(date.year, date.month, date.day);
  return midnight.subtract(Duration(days: midnight.weekday - 1));
}

/// Monday midnight of the week containing [date].
DateTime weekStart(DateTime date) => _mondayOf(date);

/// Fixed, ordered pool used to fill a card. The order matters because the
/// rotation below is an index shift into this list.
const List<String> bingoCategorySeed = [
  'Gaming',
  'Creative',
  'Learning',
  'Outdoor',
  'Social',
  'Self-Improvement',
  'Coding',
  'Photography',
  'Entertainment',
];

/// One square of a bingo card.
class BingoCell {
  final String category;
  final bool marked;

  const BingoCell({required this.category, this.marked = false});

  BingoCell copyWith({bool? marked}) =>
      BingoCell(category: category, marked: marked ?? this.marked);
}

/// An immutable 3x3 card. [cells] is always in row-major order:
/// indexes 0, 1, 2 are the first row and indexes 0, 3, 6 the first column.
class BingoCard {
  final DateTime weekStart;
  final List<BingoCell> cells;

  const BingoCard({required this.weekStart, required this.cells});

  /// Builds the canonical card for the week containing [date].
  factory BingoCard.initial(DateTime date) {
    final monday = _mondayOf(date);
    // UTC arithmetic avoids a daylight saving shift changing the day count.
    final days = DateTime.utc(monday.year, monday.month, monday.day).difference(
          DateTime.utc(1970, 1, 1),
        ).inDays;
    final shift = days ~/ 7;
    final cells = List<BingoCell>.generate(
      bingoCategorySeed.length,
      (i) => BingoCell(
        category: bingoCategorySeed[
            (i + shift) % bingoCategorySeed.length],
      ),
    );
    return BingoCard(weekStart: monday, cells: cells);
  }

  /// Three rows, three columns and two diagonals.
  int get completedLines {
    var count = 0;
    bool full(List<int> indexes) =>
        indexes.every((index) => cells[index].marked);

    for (var row = 0; row < 3; row++) {
      if (full([row * 3, row * 3 + 1, row * 3 + 2])) count++;
    }
    for (var column = 0; column < 3; column++) {
      if (full([column, column + 3, column + 6])) count++;
    }
    if (full([0, 4, 8])) count++;
    if (full([2, 4, 6])) count++;
    return count;
  }

  /// True when all eight lines are complete.
  bool get isComplete => completedLines == 8;

  /// Convenience wrapper around the top-level pure [markCategory] function.
  BingoCard mark(String categoryName) => markCategory(this, categoryName);
}

/// Returns a new card with the first unmarked cell for [categoryName] marked.
///
/// Matching is case insensitive. If the category is absent from the card or
/// every matching cell is already marked, the original card is returned, so
/// repeated calls never inflate [BingoCard.completedLines].
BingoCard markCategory(BingoCard card, String categoryName) {
  final target = categoryName.trim().toLowerCase();
  final index = card.cells.indexWhere(
    (cell) => cell.category.toLowerCase() == target && !cell.marked,
  );
  if (index < 0) return card;
  final cells = List<BingoCell>.from(card.cells);
  cells[index] = cells[index].copyWith(marked: true);
  return BingoCard(weekStart: card.weekStart, cells: cells);
}
