import 'package:disedoku/features/game/domain/domain.dart';

/// One clue position: which edge and which line.
typedef ClueAt = (ClueSide side, int lineIndex);

/// Builds a level from symbol rows, with clue targets taken from the solution.
///
/// `.` is a hole, `1` to `6` a die the player places, `a` to `f` a locked given.
LevelDefinition levelFrom({
  String id = 'fixture',
  required List<String> rows,
  List<ClueAt> clues = const [],
  Set<ClueAt> hidden = const {},
  Map<int, int> decoys = const {},
  int extraMoves = 4,
  int? moveLimit,
  int? parMoves,
}) {
  final rowCount = rows.length;
  final colCount = rows.first.length;
  final holes = <Position>{};
  final locked = <Position, PlacedDie>{};
  final solution = <Position, int>{};
  final counts = <int, int>{};

  for (var row = 0; row < rowCount; row++) {
    for (var col = 0; col < colCount; col++) {
      final position = Position(row, col);
      final symbol = rows[row][col];
      if (symbol == '.') {
        holes.add(position);
        continue;
      }
      final lockedIndex = 'abcdef'.indexOf(symbol);
      if (lockedIndex >= 0) {
        locked[position] = PlacedDie(
          value: DieValue(lockedIndex + 1),
          isLocked: true,
        );
        continue;
      }
      final value = int.parse(symbol);
      solution[position] = value;
      counts.update(value, (count) => count + 1, ifAbsent: () => 1);
    }
  }

  int valueAt(Position position) => holes.contains(position)
      ? 0
      : solution[position] ?? locked[position]?.value.value ?? 0;

  int target(ClueSide side, int lineIndex) {
    var sum = 0;
    if (side.isRow) {
      for (var col = 0; col < colCount; col++) {
        sum += valueAt(Position(lineIndex, col));
      }
    } else {
      for (var row = 0; row < rowCount; row++) {
        sum += valueAt(Position(row, lineIndex));
      }
    }
    return sum;
  }

  final emptyCount = solution.length;
  final limit = moveLimit ?? emptyCount + extraMoves;

  return LevelDefinition(
    id: id,
    rows: rowCount,
    cols: colCount,
    holes: holes,
    lockedDice: locked,
    clues: [
      for (final (side, lineIndex) in clues)
        Clue(
          id: '${side.name}-$lineIndex',
          side: side,
          lineIndex: lineIndex,
          isHidden: hidden.contains((side, lineIndex)),
          constraint: SumConstraint(target(side, lineIndex)),
        ),
    ],
    tray: [
      for (final value in counts.keys.toList()..sort())
        TrayStack(value: DieValue(value), count: counts[value]!),
      for (final value in decoys.keys.toList()..sort())
        TrayStack(
          value: DieValue(value),
          count: decoys[value]!,
          isDecoy: true,
        ),
    ],
    moveLimit: limit,
    parMoves: parMoves ?? (emptyCount < limit ? emptyCount : limit),
    solution: solution,
  );
}

/// 2x2, solution `[1 2 / 3 4]`, clues on the first row and first column.
LevelDefinition simple2({int extraMoves = 4}) => levelFrom(
  id: 'simple2',
  rows: const ['12', '34'],
  clues: const [(ClueSide.left, 0), (ClueSide.top, 0)],
  extraMoves: extraMoves,
);

/// 1x1 that wins with its only move.
LevelDefinition tinyWin() => levelFrom(
  id: 'tiny',
  rows: const ['3'],
  clues: const [(ClueSide.left, 0)],
  moveLimit: 1,
  parMoves: 1,
);

/// 2x2 with a locked 1 in the top left corner.
LevelDefinition lockedLevel() => levelFrom(
  id: 'locked',
  rows: const ['a2', '34'],
  clues: const [(ClueSide.left, 0), (ClueSide.top, 0)],
);

/// 2x2 with one hole in the top left corner.
LevelDefinition holey() => levelFrom(
  id: 'holey',
  rows: const ['.2', '34'],
  clues: const [(ClueSide.left, 0), (ClueSide.top, 1)],
);

/// 2x2 with two hidden clues.
LevelDefinition hiddenLevel() => levelFrom(
  id: 'hidden',
  rows: const ['12', '34'],
  clues: const [(ClueSide.left, 0), (ClueSide.top, 0)],
  hidden: const {(ClueSide.left, 0), (ClueSide.top, 0)},
);

/// 2x2 with two decoy sixes in the tray.
LevelDefinition decoyLevel() => levelFrom(
  id: 'decoys',
  rows: const ['12', '34'],
  clues: const [(ClueSide.left, 0), (ClueSide.top, 0)],
  decoys: const {6: 2},
);

/// Fills every empty cell of [level] in solution order, without checking
/// whether the level is already won.
GameState solve(GameEngine engine, LevelDefinition level) {
  var state = engine.newGame(level);
  for (final position in level.emptyPositions) {
    if (state.isWon) break;
    final (next, _) = engine.placeFromTray(
      state,
      DieValue(level.solutionValue(position)),
      position,
    );
    state = next;
  }
  return state;
}
