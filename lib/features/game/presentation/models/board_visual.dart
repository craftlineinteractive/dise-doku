import 'package:equatable/equatable.dart';

import 'clue_visual.dart';
import 'die_visual.dart';

/// UI view model, will be mapped from the domain model later.
class BoardCellVisual extends Equatable {
  const BoardCellVisual({
    required this.row,
    required this.col,
    this.die,
    this.isHole = false,
    this.isHighlighted = false,
    this.isHint = false,
  });

  /// A grid position with no cell in it. It still holds its slot in the grid.
  const BoardCellVisual.hole({required this.row, required this.col})
    : die = null,
      isHole = true,
      isHighlighted = false,
      isHint = false;

  final int row;
  final int col;
  final DieVisual? die;
  final bool isHole;

  /// Hover / valid drop target.
  final bool isHighlighted;
  final bool isHint;

  bool get isEmpty => !isHole && die == null;

  BoardCellVisual copyWith({
    DieVisual? die,
    bool clearDie = false,
    bool? isHighlighted,
    bool? isHint,
  }) => BoardCellVisual(
    row: row,
    col: col,
    die: clearDie ? null : (die ?? this.die),
    isHole: isHole,
    isHighlighted: isHighlighted ?? this.isHighlighted,
    isHint: isHint ?? this.isHint,
  );

  @override
  List<Object?> get props => [row, col, die, isHole, isHighlighted, isHint];
}

/// UI view model, will be mapped from the domain model later.
///
/// [cells] always holds `rows * cols` entries in row-major order; holes are
/// `BoardCellVisual.hole` entries, so a position lookup is a simple index.
class BoardVisual extends Equatable {
  const BoardVisual({
    required this.rows,
    required this.cols,
    required this.cells,
    this.clues = const [],
  }) : assert(rows > 0 && cols > 0, 'Board needs at least one cell'),
       assert(
         cells.length == rows * cols,
         'cells must hold rows * cols entries, holes included',
       );

  final int rows;
  final int cols;
  final List<BoardCellVisual> cells;
  final List<ClueVisual> clues;

  BoardCellVisual cellAt(int row, int col) => cells[row * cols + col];

  List<ClueVisual> cluesOn(ClueSide side) =>
      clues.where((clue) => clue.side == side).toList(growable: false);

  bool hasCluesOn(ClueSide side) => clues.any((clue) => clue.side == side);

  Iterable<DieVisual> get dice => cells
      .map((cell) => cell.die)
      .whereType<DieVisual>()
      .where((die) => die.kind != DieKind.ghost);

  @override
  List<Object?> get props => [rows, cols, cells, clues];
}
