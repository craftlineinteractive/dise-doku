import 'clue_visual.dart';
import 'die_visual.dart';
import 'tray_visual.dart';
import 'board_visual.dart';

/// Mock boards for the gallery, the preview screen and the tests.
///
/// This is throwaway presentation data: clue sums are computed from the dice
/// in the line so every board looks coherent. It is never used by game rules.
abstract final class MockBoards {
  /// Plain 4x4: a pending, a matched and a mismatch clue.
  static BoardVisual simple4x4() => _build(
    rows: 4,
    cols: 4,
    dice: const {
      (0, 0): DieVisual(value: 2),
      (1, 3): DieVisual(value: 3),
      (2, 1): DieVisual(value: 5),
      (3, 3): DieVisual(value: 4),
    },
    clues: const [
      _ClueSpec(ClueSide.top, 0, 6),
      _ClueSpec(ClueSide.top, 3, 7),
      _ClueSpec(ClueSide.left, 2, 5),
      _ClueSpec(ClueSide.right, 1, 3),
      _ClueSpec(ClueSide.right, 2, 4),
      _ClueSpec(ClueSide.bottom, 1, 6),
    ],
  );

  /// Irregular 5x5 with holes, like the reference: clues on top, left, right.
  static BoardVisual staggered() => _build(
    rows: 5,
    cols: 5,
    holes: const {(0, 0), (0, 4), (4, 4), (3, 2)},
    dice: const {
      (1, 1): DieVisual(value: 3),
      (2, 3): DieVisual(value: 5),
      (3, 1): DieVisual(value: 2),
      (4, 2): DieVisual(value: 6),
    },
    clues: const [
      _ClueSpec(ClueSide.top, 1, 5),
      _ClueSpec(ClueSide.top, 3, 5),
      _ClueSpec(ClueSide.left, 1, 8),
      _ClueSpec(ClueSide.left, 2, 5),
      _ClueSpec(ClueSide.right, 1, 2),
      _ClueSpec(ClueSide.right, 3, 2),
      _ClueSpec(ClueSide.right, 4, 6),
      _ClueSpec(ClueSide.bottom, 2, 9),
    ],
  );

  /// 4x4 with locked dice: their lines are already matched.
  static BoardVisual locked() => _build(
    rows: 4,
    cols: 4,
    dice: const {
      (0, 3): DieVisual(value: 2),
      (1, 1): DieVisual(value: 6, kind: DieKind.locked),
      (1, 2): DieVisual(value: 1, kind: DieKind.locked),
      (2, 1): DieVisual(value: 3),
    },
    clues: const [
      _ClueSpec(ClueSide.top, 1, 9),
      _ClueSpec(ClueSide.top, 2, 1),
      _ClueSpec(ClueSide.left, 1, 7),
      _ClueSpec(ClueSide.right, 0, 2),
    ],
  );

  /// 4x4 with decoys on the board and hidden clues.
  static BoardVisual hiddenDecoys() => _build(
    rows: 4,
    cols: 4,
    dice: const {
      (0, 1): DieVisual(value: 5, kind: DieKind.decoy),
      (1, 3): DieVisual(value: 4, kind: DieKind.decoy),
      (2, 0): DieVisual(value: 2),
      (3, 2): DieVisual(value: 6),
    },
    clues: const [
      _ClueSpec(ClueSide.top, 1, 5, hidden: true),
      _ClueSpec(ClueSide.top, 3, 4, hidden: true),
      _ClueSpec(ClueSide.left, 2, 9),
      _ClueSpec(ClueSide.right, 3, 6),
      _ClueSpec(ClueSide.bottom, 0, 4, hidden: true),
    ],
  );

  /// Empty board with clues on every side. Used by layout tests.
  static BoardVisual uniform({required int rows, required int cols}) => _build(
    rows: rows,
    cols: cols,
    dice: const {},
    clues: [
      for (var i = 0; i < cols; i++) _ClueSpec(ClueSide.top, i, 6),
      for (var i = 0; i < rows; i++) _ClueSpec(ClueSide.left, i, 5),
    ],
  );

  /// Tray with two used-up slots so the ghost dice show.
  static TrayVisual tray() => const TrayVisual(
    slots: [
      TraySlotVisual(value: 1, count: 2),
      TraySlotVisual(value: 2, count: 0),
      TraySlotVisual(value: 3, count: 1),
      TraySlotVisual(value: 4, count: 3),
      TraySlotVisual(value: 5, count: 0),
      TraySlotVisual(value: 6, count: 2),
    ],
  );

  static List<BoardVisual> get all => [
    simple4x4(),
    staggered(),
    locked(),
    hiddenDecoys(),
  ];

  static List<String> get names => const [
    'Simple 4x4',
    'Staggered 5x5',
    'Locked dice',
    'Hidden and decoys',
  ];
}

class _ClueSpec {
  const _ClueSpec(
    this.side,
    this.lineIndex,
    this.target, {
    this.hidden = false,
  });

  final ClueSide side;
  final int lineIndex;
  final int target;
  final bool hidden;
}

BoardVisual _build({
  required int rows,
  required int cols,
  required Map<(int, int), DieVisual> dice,
  required List<_ClueSpec> clues,
  Set<(int, int)> holes = const {},
}) {
  final cells = <BoardCellVisual>[
    for (var row = 0; row < rows; row++)
      for (var col = 0; col < cols; col++)
        if (holes.contains((row, col)))
          BoardCellVisual.hole(row: row, col: col)
        else
          BoardCellVisual(row: row, col: col, die: dice[(row, col)]),
  ];

  final board = BoardVisual(
    rows: rows,
    cols: cols,
    cells: List.unmodifiable(cells),
    clues: [
      for (final spec in clues)
        ClueVisual(
          side: spec.side,
          lineIndex: spec.lineIndex,
          target: spec.target,
          current: _lineSum(spec.side, spec.lineIndex, rows, cols, cells),
          state: spec.hidden
              ? ClueState.hidden
              : _stateFor(
                  _lineSum(spec.side, spec.lineIndex, rows, cols, cells),
                  spec.target,
                ),
        ),
    ],
  );
  return board;
}

int _lineSum(
  ClueSide side,
  int lineIndex,
  int rows,
  int cols,
  List<BoardCellVisual> cells,
) {
  var sum = 0;
  if (side == ClueSide.left || side == ClueSide.right) {
    for (var col = 0; col < cols; col++) {
      sum += _valueOf(cells[lineIndex * cols + col]);
    }
  } else {
    for (var row = 0; row < rows; row++) {
      sum += _valueOf(cells[row * cols + lineIndex]);
    }
  }
  return sum;
}

int _valueOf(BoardCellVisual cell) {
  final die = cell.die;
  if (die == null || die.kind == DieKind.decoy) return 0;
  return die.value;
}

ClueState _stateFor(int current, int target) {
  if (current == 0) return ClueState.pending;
  if (current == target) return ClueState.matched;
  if (current > target) return ClueState.mismatch;
  return ClueState.pending;
}
