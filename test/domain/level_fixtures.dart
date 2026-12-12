import 'package:disedoku/features/game/domain/domain.dart';

/// One clue position: which edge and which line.
typedef ClueAt = (ClueSide side, int lineIndex);

/// Builds a level from symbol rows, with clue targets taken from the solution.
///
/// `.` is a hole, `1` to `6` a die the player places, `a` to `f` a locked given.
///
/// The builder follows rules v2: every line with a cell gets a clue when the
/// caller did not name one, the palette holds at least two faces, and a limited
/// stack keeps one spare die on top of what the solution needs.
LevelDefinition levelFrom({
  String id = 'fixture',
  required List<String> rows,
  List<ClueAt> clues = const [],
  Set<ClueAt> hidden = const {},
  Map<int, int> decoys = const {},
  int extraMoves = 4,
  int? moveLimit,
  int? parMoves,
  int spare = 1,
  bool unlimited = false,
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

  /// True when a row or column still holds a playable cell.
  bool rowHasCells(int row) =>
      [for (var col = 0; col < colCount; col++) Position(row, col)]
          .any((p) => !holes.contains(p));
  bool colHasCells(int col) =>
      [for (var row = 0; row < rowCount; row++) Position(row, col)]
          .any((p) => !holes.contains(p));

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

  // R5: no cell may be invisible. A row clue covers its whole row, so only
  // cells with no clue on either line get one added.
  final allClues = <ClueAt>[...clues];
  final covered = <Position>{};
  void cover() {
    covered.clear();
    for (final (side, line) in allClues) {
      for (var i = 0; i < (side.isRow ? colCount : rowCount); i++) {
        final position = side.isRow ? Position(line, i) : Position(i, line);
        if (!holes.contains(position)) covered.add(position);
      }
    }
  }

  bool anyUncovered(Iterable<Position> line) =>
      line.any((position) => !covered.contains(position));

  cover();
  for (var row = 0; row < rowCount; row++) {
    final line = [for (var col = 0; col < colCount; col++) Position(row, col)];
    if (rowHasCells(row) &&
        anyUncovered(line) &&
        !allClues.contains((ClueSide.left, row))) {
      allClues.add((ClueSide.left, row));
      cover();
    }
  }
  for (var col = 0; col < colCount; col++) {
    final line = [for (var row = 0; row < rowCount; row++) Position(row, col)];
    if (colHasCells(col) &&
        anyUncovered(line) &&
        !allClues.contains((ClueSide.top, col))) {
      allClues.add((ClueSide.top, col));
      cover();
    }
  }

  // R2: two to four faces, one spare die per limited stack.
  final used = counts.keys.toList()..sort();
  final palette = [...used];
  if (palette.length < 2) {
    final extra = palette.isEmpty ? 1 : (palette.first == 6 ? 1 : palette.first + 1);
    palette.add(extra);
  }
  palette.sort();

  final emptyCount = solution.length;
  final int? limit = unlimited ? null : (moveLimit ?? emptyCount + extraMoves);

  return LevelDefinition(
    id: id,
    rows: rowCount,
    cols: colCount,
    holes: holes,
    lockedDice: locked,
    clues: [
      for (final (side, lineIndex) in allClues)
        Clue(
          id: '${side.name}-$lineIndex',
          side: side,
          lineIndex: lineIndex,
          isHidden: hidden.contains((side, lineIndex)),
          constraint: SumConstraint(target(side, lineIndex)),
        ),
    ],
    tray: [
      for (final value in palette)
        TrayStack(
          value: DieValue(value),
          count: (counts[value] ?? 1) + spare,
        ),
      for (final value in decoys.keys.toList()..sort())
        TrayStack(
          value: DieValue(value),
          count: decoys[value]!,
          isDecoy: true,
        ),
    ],
    moveLimit: limit,
    parMoves: parMoves ?? emptyCount,
    solution: solution,
  );
}

/// 2x2, solution `[1 2 / 3 4]`, every line quoted.
LevelDefinition simple2({int extraMoves = 4}) => levelFrom(
  id: 'simple2',
  rows: const ['12', '34'],
  clues: const [(ClueSide.left, 0), (ClueSide.top, 0)],
  extraMoves: extraMoves,
);

/// 1x2 that wins with its only move.
LevelDefinition tinyWin() => levelFrom(
  id: 'tiny',
  rows: const ['c3'],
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
