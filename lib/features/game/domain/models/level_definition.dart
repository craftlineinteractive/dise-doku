import 'package:equatable/equatable.dart';

import 'cell.dart';
import 'clue.dart';
import 'die_value.dart';
import 'placed_die.dart';
import 'position.dart';
import 'tray_stack.dart';

/// A level is malformed: the message names the field and the problem.
class LevelException implements Exception {
  const LevelException(this.message);

  final String message;

  @override
  String toString() => 'LevelException: $message';
}

/// A hand-made level: grid, givens, clues, tray, move budget and the solution.
///
/// [solution] holds one value for every playable cell that is not locked. Hints
/// read it, and `validate()` uses it to prove the level is solvable.
class LevelDefinition extends Equatable {
  LevelDefinition({
    required this.id,
    required this.rows,
    required this.cols,
    Set<Position> holes = const {},
    Map<Position, PlacedDie> lockedDice = const {},
    required List<Clue> clues,
    required List<TrayStack> tray,
    required this.moveLimit,
    required this.parMoves,
    Map<Position, int> solution = const {},
  }) : holes = Set.unmodifiable(holes),
       lockedDice = Map.unmodifiable(lockedDice),
       clues = List.unmodifiable(clues),
       tray = List.unmodifiable(tray),
       solution = Map.unmodifiable(solution);

  final String id;
  final int rows;
  final int cols;
  final Set<Position> holes;
  final Map<Position, PlacedDie> lockedDice;
  final List<Clue> clues;
  final List<TrayStack> tray;
  final int moveLimit;
  final int parMoves;
  final Map<Position, int> solution;

  bool isInside(Position position) => position.isInside(rows, cols);

  bool isHole(Position position) => holes.contains(position);

  /// Every grid slot, holes included, in row-major order.
  List<Cell> get grid => [
    for (var row = 0; row < rows; row++)
      for (var col = 0; col < cols; col++)
        Cell(position: Position(row, col), isHole: holes.contains(Position(row, col))),
  ];

  /// Playable cells in row-major order.
  List<Position> get playablePositions => [
    for (var row = 0; row < rows; row++)
      for (var col = 0; col < cols; col++)
        if (!holes.contains(Position(row, col))) Position(row, col),
  ];

  /// Playable cells that start empty, in row-major order.
  List<Position> get emptyPositions => [
    for (final position in playablePositions)
      if (!lockedDice.containsKey(position)) position,
  ];

  /// The cells of one line, holes left out, in line order.
  List<Position> linePositions(ClueSide side, int lineIndex) {
    final positions = <Position>[];
    if (side.isRow) {
      if (lineIndex < 0 || lineIndex >= rows) return positions;
      for (var col = 0; col < cols; col++) {
        final position = Position(lineIndex, col);
        if (!holes.contains(position)) positions.add(position);
      }
    } else {
      if (lineIndex < 0 || lineIndex >= cols) return positions;
      for (var row = 0; row < rows; row++) {
        final position = Position(row, lineIndex);
        if (!holes.contains(position)) positions.add(position);
      }
    }
    return positions;
  }

  int trayCount(DieValue value, {bool isDecoy = false}) => tray
      .where((stack) => stack.value == value && stack.isDecoy == isDecoy)
      .fold(0, (sum, stack) => sum + stack.count);

  /// The value the solution gives a cell, or 0 for a cell the solution skips.
  int solutionValue(Position position) => solution[position] ?? 0;

  /// Throws [LevelException] with every problem it finds, joined by `; `.
  void validate() {
    final errors = <String>[];

    if (id.trim().isEmpty) errors.add('id is empty');
    if (rows < 1 || cols < 1) {
      errors.add('rows and cols must be at least 1 (got ${rows}x$cols)');
    }
    if (moveLimit < 1) errors.add('moveLimit must be at least 1 (got $moveLimit)');
    if (parMoves < 0 || parMoves > moveLimit) {
      errors.add('parMoves must be 0 to moveLimit ($moveLimit), got $parMoves');
    }

    for (final hole in holes) {
      if (!hole.isInside(rows, cols)) {
        errors.add('hole $hole is outside the ${rows}x$cols grid');
      }
    }

    for (final entry in lockedDice.entries) {
      final position = entry.key;
      if (!position.isInside(rows, cols)) {
        errors.add('locked die at $position is outside the grid');
      } else if (holes.contains(position)) {
        errors.add('locked die at $position sits on a hole');
      }
      if (!entry.value.isLocked) {
        errors.add('locked die at $position is not marked as locked');
      }
    }

    final seenClueIds = <String>{};
    for (final clue in clues) {
      if (!seenClueIds.add(clue.id)) {
        errors.add('duplicate clue id "${clue.id}"');
      }
      final lineCount = clue.side.isRow ? rows : cols;
      if (clue.lineIndex < 0 || clue.lineIndex >= lineCount) {
        errors.add(
          'clue "${clue.id}" has line ${clue.lineIndex}, '
          'but ${clue.side.name} lines are 0 to ${lineCount - 1}',
        );
      } else if (linePositions(clue.side, clue.lineIndex).isEmpty) {
        errors.add('clue "${clue.id}" sits on a line with no cells');
      }
    }

    final seenStacks = <String>{};
    for (final stack in tray) {
      final key = '${stack.value.value}-${stack.isDecoy}';
      if (!seenStacks.add(key)) {
        errors.add(
          'duplicate tray stack for value ${stack.value.value}'
          '${stack.isDecoy ? ' (decoy)' : ''}',
        );
      }
      if (stack.count < 0) {
        errors.add('tray stack $key has a negative count');
      }
    }

    final emptyCells = emptyPositions;
    if (solution.isEmpty) {
      errors.add('solution is empty');
    } else {
      final solutionCounts = <int, int>{};
      for (final entry in solution.entries) {
        final position = entry.key;
        final value = entry.value;
        if (!position.isInside(rows, cols)) {
          errors.add('solution cell $position is outside the grid');
          continue;
        }
        if (holes.contains(position)) {
          errors.add('solution cell $position sits on a hole');
          continue;
        }
        if (lockedDice.containsKey(position)) {
          errors.add('solution cell $position is a locked given');
          continue;
        }
        if (value < DieValue.min || value > DieValue.max) {
          errors.add('solution cell $position has value $value, expected 1 to 6');
          continue;
        }
        solutionCounts.update(value, (count) => count + 1, ifAbsent: () => 1);
      }

      for (final position in emptyCells) {
        if (!solution.containsKey(position)) {
          errors.add('solution has no value for the empty cell $position');
        }
      }

      for (final entry in solutionCounts.entries) {
        final needed = entry.value;
        final available = trayCount(DieValue(entry.key));
        if (needed > available) {
          errors.add(
            'the tray has $available dice of value ${entry.key}, '
            'but the solution needs $needed',
          );
        }
      }

      for (final clue in clues) {
        final positions = linePositions(clue.side, clue.lineIndex);
        if (positions.isEmpty) continue;
        final values = [
          for (final position in positions)
            solution[position] ?? lockedDice[position]?.value.value ?? 0,
        ];
        if (!clue.constraint.isSatisfied(values)) {
          errors.add(
            'clue "${clue.id}" is not solved by the solution '
            '(${values.join(' + ')})',
          );
        }
      }
    }

    if (errors.isNotEmpty) throw LevelException(errors.join('; '));
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'rows': rows,
    'cols': cols,
    'holes': [for (final hole in holes) hole.toJson()],
    'locked': [
      for (final entry in lockedDice.entries)
        {'position': entry.key.toJson(), 'die': entry.value.toJson()},
    ],
    'clues': [for (final clue in clues) clue.toJson()],
    'tray': [for (final stack in tray) stack.toJson()],
    'moveLimit': moveLimit,
    'parMoves': parMoves,
    'solution': [
      for (final entry in solution.entries)
        {'position': entry.key.toJson(), 'value': entry.value},
    ],
  };

  factory LevelDefinition.fromJson(Map<String, Object?> json) {
    List<Map<String, Object?>> objects(Object? value) => [
      for (final entry in (value as List? ?? const []))
        entry as Map<String, Object?>,
    ];

    return LevelDefinition(
      id: json['id']! as String,
      rows: json['rows']! as int,
      cols: json['cols']! as int,
      holes: {
        for (final hole in objects(json['holes'])) Position.fromJson(hole),
      },
      lockedDice: {
        for (final entry in objects(json['locked']))
          Position.fromJson(entry['position']! as Map<String, Object?>):
              PlacedDie.fromJson(entry['die']! as Map<String, Object?>),
      },
      clues: [for (final clue in objects(json['clues'])) Clue.fromJson(clue)],
      tray: [for (final stack in objects(json['tray'])) TrayStack.fromJson(stack)],
      moveLimit: json['moveLimit']! as int,
      parMoves: json['parMoves']! as int,
      solution: {
        for (final entry in objects(json['solution']))
          Position.fromJson(entry['position']! as Map<String, Object?>):
              entry['value']! as int,
      },
    );
  }

  @override
  List<Object?> get props => [
    id,
    rows,
    cols,
    holes,
    lockedDice,
    clues,
    tray,
    moveLimit,
    parMoves,
    solution,
  ];
}
