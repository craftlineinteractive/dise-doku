import 'dart:ui';

/// Where the cells of a board sit on the screen.
///
/// The board solves its cell size and gap from the space it gets, so the page
/// cannot guess them. [BoardView] reports one of these after a layout; the drag
/// layer uses it to turn a finger position into a cell.
class BoardGeometry {
  const BoardGeometry({
    required this.origin,
    required this.cell,
    required this.gap,
    required this.rowOffset,
    required this.colOffset,
    required this.rows,
    required this.cols,
  });

  /// Top-left corner of the grid, in global coordinates.
  final Offset origin;

  /// Size of one cell and the gap between two cells.
  final double cell;
  final double gap;

  /// One when a ring of clue tiles sits before the first cell.
  final int rowOffset;
  final int colOffset;

  /// Rows and columns of the grid itself, without the clue ring.
  final int rows;
  final int cols;

  double get step => cell + gap;

  Offset topLeftOf(int row, int col) =>
      origin + Offset((col + colOffset) * step, (row + rowOffset) * step);

  Rect rectFor(int row, int col) => topLeftOf(row, col) & Size(cell, cell);

  /// The cell under [global], or null when the point is in a gap or outside.
  (int, int)? cellAt(Offset global) {
    final local = global - origin;
    if (local.dx < 0 || local.dy < 0) return null;
    final col = (local.dx ~/ step) - colOffset;
    final row = (local.dy ~/ step) - rowOffset;
    if (row < 0 || col < 0 || row >= rows || col >= cols) return null;
    if (!rectFor(row, col).contains(global)) return null;
    return (row, col);
  }
}
