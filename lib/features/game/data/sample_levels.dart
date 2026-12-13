import '../domain/domain.dart';

/// Five hand-made levels with a verified solution each.
///
/// The layout is written as rows of symbols:
/// - `.` a hole, no cell
/// - `1` to `6` a die the player must place
/// - `a` to `f` a locked given, value 1 to 6
///
/// Clue targets, tray counts, the move limit and the par are derived from the
/// solution, so the numbers cannot drift apart.
abstract final class SampleLevels {
  static final List<LevelDefinition> all = [
    _firstSteps(),
    _staggered(),
    _locked(),
    _hiddenClues(),
    _decoys(),
  ];

  /// Levels repeat when the player goes past the last sample level.
  static LevelDefinition forNumber(int number) {
    final index = (number - 1) % all.length;
    return all[index < 0 ? index + all.length : index];
  }

  /// 3x3, small faces, no givens: the fallback tutorial level.
  static LevelDefinition _firstSteps() => _build(
    id: 'sample_1_first_steps',
    rows: const ['123', '231', '312'],
    clues: const [
      _ClueSpec(ClueSide.top, 0),
      _ClueSpec(ClueSide.left, 0),
      _ClueSpec(ClueSide.right, 2),
      _ClueSpec(ClueSide.bottom, 1),
    ],
  );

  /// 3x3 with holes in the corners.
  static LevelDefinition _staggered() => _build(
    id: 'sample_2_staggered',
    rows: const ['.12', '231', '23.'],
    clues: const [
      _ClueSpec(ClueSide.top, 1),
      _ClueSpec(ClueSide.left, 1),
      _ClueSpec(ClueSide.right, 0),
      _ClueSpec(ClueSide.bottom, 1),
    ],
  );

  /// 3x3 with two locked givens in the top row.
  static LevelDefinition _locked() => _build(
    id: 'sample_3_locked',
    rows: const ['ab3', '312', '123'],
    clues: const [
      _ClueSpec(ClueSide.top, 2),
      _ClueSpec(ClueSide.left, 0),
      _ClueSpec(ClueSide.right, 1),
      _ClueSpec(ClueSide.bottom, 0),
    ],
  );

  /// 3x3 with a hidden clue.
  static LevelDefinition _hiddenClues() => _build(
    id: 'sample_4_hidden',
    rows: const ['412', '143', '321'],
    clues: const [
      _ClueSpec(ClueSide.top, 0),
      _ClueSpec(ClueSide.top, 2, hidden: true),
      _ClueSpec(ClueSide.left, 1),
      _ClueSpec(ClueSide.right, 2),
    ],
  );

  /// 3x3 with decoy dice in the tray: two sixes that are not needed.
  static LevelDefinition _decoys() => _build(
    id: 'sample_5_decoys',
    rows: const ['123', '312', '231'],
    decoyDice: const {6: 2},
    clues: const [
      _ClueSpec(ClueSide.top, 0),
      _ClueSpec(ClueSide.left, 0),
      _ClueSpec(ClueSide.right, 1),
      _ClueSpec(ClueSide.bottom, 2),
    ],
  );
}

class _ClueSpec {
  const _ClueSpec(this.side, this.lineIndex, {this.hidden = false});

  final ClueSide side;
  final int lineIndex;
  final bool hidden;
}

int? _lockedValue(String symbol) {
  const faces = 'abcdef';
  final index = faces.indexOf(symbol);
  return index < 0 ? null : index + 1;
}

LevelDefinition _build({
  required String id,
  required List<String> rows,
  required List<_ClueSpec> clues,
  Map<int, int> decoyDice = const {},
  int extraMoves = 6,
}) {
  final rowCount = rows.length;
  final colCount = rows.first.length;
  final holes = <Position>{};
  final locked = <Position, PlacedDie>{};
  final solution = <Position, int>{};
  final counts = <int, int>{};

  for (var row = 0; row < rowCount; row++) {
    final symbols = rows[row];
    if (symbols.length != colCount) {
      throw ArgumentError('Row $row of $id is ${symbols.length} wide, expected $colCount');
    }
    for (var col = 0; col < colCount; col++) {
      final position = Position(row, col);
      final symbol = symbols[col];
      if (symbol == '.') {
        holes.add(position);
        continue;
      }
      final lockedValue = _lockedValue(symbol);
      if (lockedValue != null) {
        locked[position] = PlacedDie(
          value: DieValue(lockedValue),
          isLocked: true,
        );
        continue;
      }
      final value = int.tryParse(symbol);
      if (value == null || value < DieValue.min || value > DieValue.max) {
        throw ArgumentError('Bad cell "$symbol" in $id at $position');
      }
      solution[position] = value;
      counts.update(value, (count) => count + 1, ifAbsent: () => 1);
    }
  }

  // Rules v2: every stack holds exactly the dice the solution needs of that
  // face, and the palette holds at least two faces.
  final used = counts.keys.toList()..sort();
  final palette = [...used];
  if (palette.length < 2) {
    palette.add(palette.isEmpty ? 1 : (palette.first == 6 ? 1 : palette.first + 1));
    palette.sort();
  }

  final tray = <TrayStack>[
    for (final value in palette)
      TrayStack(value: DieValue(value), count: counts[value] ?? 1),
    for (final value in decoyDice.keys.toList()..sort())
      TrayStack(
        value: DieValue(value),
        count: decoyDice[value]!,
        isDecoy: true,
      ),
  ];

  return LevelDefinition(
    id: id,
    rows: rowCount,
    cols: colCount,
    holes: holes,
    lockedDice: locked,
    clues: [
      for (final spec in _withEveryLine(clues, rowCount, colCount, holes))
        Clue(
          id: '${spec.side.name}-${spec.lineIndex}',
          side: spec.side,
          lineIndex: spec.lineIndex,
          isHidden: spec.hidden,
          constraint: SumConstraint(
            _target(spec.side, spec.lineIndex, rowCount, colCount, holes, solution, locked),
          ),
        ),
    ],
    tray: tray,
    moveLimit: solution.length + extraMoves,
    parMoves: solution.length,
    solution: solution,
  );
}

/// Rules v2: every playable cell must sit on a quoted line. Adds a clue for
/// every row and column that has a cell but no clue of its own.
List<_ClueSpec> _withEveryLine(
  List<_ClueSpec> clues,
  int rowCount,
  int colCount,
  Set<Position> holes,
) {
  final out = <_ClueSpec>[...clues];
  final covered = <Position>{};
  void cover() {
    covered.clear();
    for (final spec in out) {
      final count = spec.side.isRow ? colCount : rowCount;
      for (var i = 0; i < count; i++) {
        final position = spec.side.isRow
            ? Position(spec.lineIndex, i)
            : Position(i, spec.lineIndex);
        if (!holes.contains(position)) covered.add(position);
      }
    }
  }

  cover();
  for (var row = 0; row < rowCount; row++) {
    final line = [for (var col = 0; col < colCount; col++) Position(row, col)];
    if (line.any((p) => !holes.contains(p) && !covered.contains(p))) {
      out.add(_ClueSpec(ClueSide.left, row));
      cover();
    }
  }
  for (var col = 0; col < colCount; col++) {
    final line = [for (var row = 0; row < rowCount; row++) Position(row, col)];
    if (line.any((p) => !holes.contains(p) && !covered.contains(p))) {
      out.add(_ClueSpec(ClueSide.top, col));
      cover();
    }
  }
  return out;
}

int _target(
  ClueSide side,
  int lineIndex,
  int rowCount,
  int colCount,
  Set<Position> holes,
  Map<Position, int> solution,
  Map<Position, PlacedDie> locked,
) {
  var sum = 0;
  if (side.isRow) {
    for (var col = 0; col < colCount; col++) {
      sum += _valueAt(Position(lineIndex, col), holes, solution, locked);
    }
  } else {
    for (var row = 0; row < rowCount; row++) {
      sum += _valueAt(Position(row, lineIndex), holes, solution, locked);
    }
  }
  return sum;
}

int _valueAt(
  Position position,
  Set<Position> holes,
  Map<Position, int> solution,
  Map<Position, PlacedDie> locked,
) {
  if (holes.contains(position)) return 0;
  return solution[position] ?? locked[position]?.value.value ?? 0;
}
