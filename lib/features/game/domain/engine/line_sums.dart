import '../models/clue.dart';
import '../models/level_definition.dart';
import '../models/placed_die.dart';
import '../models/position.dart';

/// Row and column sums of one board, computed in a single pass over the dice.
///
/// [copyWithDelta] keeps the other lines untouched, so a move only touches the
/// two rows and two columns that change.
class LineSums {
  LineSums._({
    required this.rows,
    required this.cols,
    required List<int> rowSums,
    required List<int> colSums,
  }) : _rowSums = List.unmodifiable(rowSums),
       _colSums = List.unmodifiable(colSums);

  factory LineSums.of(
    LevelDefinition level,
    Map<Position, PlacedDie> dice, {
    bool countDecoys = true,
  }) {
    final rowSums = List<int>.filled(level.rows, 0);
    final colSums = List<int>.filled(level.cols, 0);
    for (final entry in dice.entries) {
      final die = entry.value;
      if (!countDecoys && die.isDecoy) continue;
      final position = entry.key;
      if (!position.isInside(level.rows, level.cols)) continue;
      rowSums[position.row] += die.value.value;
      colSums[position.col] += die.value.value;
    }
    return LineSums._(
      rows: level.rows,
      cols: level.cols,
      rowSums: rowSums,
      colSums: colSums,
    );
  }

  final int rows;
  final int cols;
  final List<int> _rowSums;
  final List<int> _colSums;

  int rowSum(int row) => _rowSums[row];

  int columnSum(int column) => _colSums[column];

  /// Sum of the line a clue sits on.
  int sumFor(ClueSide side, int lineIndex) =>
      side.isRow ? rowSum(lineIndex) : columnSum(lineIndex);

  /// The sum of every die on the board.
  int get total => _rowSums.fold(0, (sum, value) => sum + value);

  /// A copy with the two lines of [removed] and of [added] adjusted.
  LineSums copyWithDelta({
    Position? removed,
    int removedValue = 0,
    Position? added,
    int addedValue = 0,
  }) {
    final rowSums = [..._rowSums];
    final colSums = [..._colSums];
    if (removed != null) {
      if (removed.row >= 0 && removed.row < rows) {
        rowSums[removed.row] -= removedValue;
      }
      if (removed.col >= 0 && removed.col < cols) {
        colSums[removed.col] -= removedValue;
      }
    }
    if (added != null) {
      if (added.row >= 0 && added.row < rows) {
        rowSums[added.row] += addedValue;
      }
      if (added.col >= 0 && added.col < cols) {
        colSums[added.col] += addedValue;
      }
    }
    return LineSums._(
      rows: rows,
      cols: cols,
      rowSums: rowSums,
      colSums: colSums,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LineSums &&
      other.rows == rows &&
      other.cols == cols &&
      _listEquals(other._rowSums, _rowSums) &&
      _listEquals(other._colSums, _colSums);

  @override
  int get hashCode =>
      Object.hash(rows, cols, Object.hashAll(_rowSums), Object.hashAll(_colSums));

  @override
  String toString() => 'LineSums(rows: $_rowSums, cols: $_colSums)';
}

bool _listEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
