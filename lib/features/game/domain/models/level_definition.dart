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

/// A level: grid, givens, clues, palette, move budget and one solution.
///
/// Since rules v2 a cell that [solution] skips stays empty, and a tray stack
/// with a null [TrayStack.count] is unlimited. [solution] is the smallest set
/// of placements the level expects, [parMoves] of them.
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
    this.tierName = '',
    this.difficulty = 0,
    List<String> tags = const [],
  }) : holes = Set.unmodifiable(holes),
       lockedDice = Map.unmodifiable(lockedDice),
       clues = List.unmodifiable(clues),
       tray = List.unmodifiable(tray),
       solution = Map.unmodifiable(solution),
       tags = List.unmodifiable(tags);

  /// The newest level JSON. Older files are not read.
  static const int schemaVersion = 3;

  /// No clue may ask for more than this.
  static const int maxTarget = 18;

  /// The palette holds this many distinct values at least, and at most.
  static const int minPaletteValues = 2;
  static const int maxPaletteValues = 4;

  final String id;
  final int rows;
  final int cols;
  final Set<Position> holes;
  final Map<Position, PlacedDie> lockedDice;
  final List<Clue> clues;
  final List<TrayStack> tray;

  /// Null means unlimited moves.
  final int? moveLimit;

  final int parMoves;
  final Map<Position, int> solution;

  /// `easy`, `medium` or `hard`, from schema 3. Empty in hand-made levels.
  final String tierName;

  /// The level's difficulty score, for the level table and the lab.
  final int difficulty;

  /// Free markers such as `peak` or `hidden`.
  final List<String> tags;

  bool get isUnlimitedMoves => moveLimit == null;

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

  /// The distinct palette values, sorted.
  List<DieValue> get trayValues {
    final values = <int>{for (final stack in tray) stack.value.value};
    return [for (final value in values.toList()..sort()) DieValue(value)];
  }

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

  /// The stack for [value], decoy stacks aside.
  TrayStack? stackFor(DieValue value, {bool isDecoy = false}) {
    for (final stack in tray) {
      if (stack.value == value && stack.isDecoy == isDecoy) return stack;
    }
    return null;
  }

  /// Dice left of [value], or null when the stack is unlimited or missing.
  int? trayCount(DieValue value, {bool isDecoy = false}) {
    final stack = stackFor(value, isDecoy: isDecoy);
    if (stack == null) return 0;
    return stack.count;
  }

  /// True when the palette holds [value] and a die of it is still available.
  bool trayCanPlace(DieValue value, {bool isDecoy = false}) {
    final stack = stackFor(value, isDecoy: isDecoy);
    return stack != null && stack.hasLeft;
  }

  /// The value the solution gives a cell, or 0 for a cell it leaves empty.
  int solutionValue(Position position) => solution[position] ?? 0;

  /// True when some clue sits on the row or column of [position].
  bool hasClueOnLine(Position position) => clues.any(
    (clue) => clue.side.isRow
        ? clue.lineIndex == position.row
        : clue.lineIndex == position.col,
  );

  /// Throws [LevelException] with every problem it finds, joined by `; `.
  void validate() {
    final errors = <String>[];

    if (id.trim().isEmpty) errors.add('id is empty');
    if (rows < 1 || cols < 1) {
      errors.add('rows and cols must be at least 1 (got ${rows}x$cols)');
    }
    final limit = moveLimit;
    if (limit != null && limit < 1) {
      errors.add('moveLimit must be at least 1, or null for unlimited (got $limit)');
    }
    if (parMoves < 0) errors.add('parMoves must not be negative (got $parMoves)');
    if (limit != null && parMoves > limit) {
      errors.add('parMoves must be 0 to moveLimit ($limit), got $parMoves');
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

    // R2: the tray is a small palette, and a limited stack holds at least the
    // dice the solution needs.
    final seenStacks = <String>{};
    for (final stack in tray) {
      final key = '${stack.value.value}-${stack.isDecoy}';
      if (!seenStacks.add(key)) {
        errors.add(
          'duplicate tray stack for value ${stack.value.value}'
          '${stack.isDecoy ? ' (decoy)' : ''}',
        );
      }
      final count = stack.count;
      if (count != null && count < 0) {
        errors.add('tray stack $key has a negative count');
      }
    }
    // The palette rule counts the real stacks only: a legacy decoy stack is
    // extra and never needed.
    final paletteValues = {
      for (final stack in tray)
        if (!stack.isDecoy) stack.value.value,
    };
    final values = paletteValues.length;
    if (tray.isEmpty) {
      errors.add('tray is empty');
    } else if (values < minPaletteValues || values > maxPaletteValues) {
      errors.add(
        'tray has $values distinct values, expected '
        '$minPaletteValues to $maxPaletteValues',
      );
    }

    // R5: no playable cell may be invisible to every clue.
    for (final position in playablePositions) {
      if (!hasClueOnLine(position)) {
        errors.add('cell $position sits on no clued line, so make it a hole');
      }
    }

    final maxTrayValue = paletteValues.isEmpty
        ? DieValue.max
        : paletteValues.reduce((a, b) => a > b ? a : b);

    for (final clue in clues) {
      final target = clue.target;
      if (target == null) continue;
      if (target > maxTarget) {
        errors.add('clue "${clue.id}" wants $target, but the limit is $maxTarget');
      }
      final positions = linePositions(clue.side, clue.lineIndex);
      var lockedSum = 0;
      var free = 0;
      for (final position in positions) {
        final die = lockedDice[position];
        if (die != null) {
          lockedSum += die.value.value;
        } else {
          free++;
        }
      }
      // R6: the target must be reachable, and the line needs no more dice than
      // it has free cells.
      if (target < lockedSum) {
        errors.add(
          'clue "${clue.id}" wants $target, below its locked sum $lockedSum',
        );
      } else if (lockedSum + free * maxTrayValue < target) {
        errors.add(
          'clue "${clue.id}" wants $target, above the ${lockedSum + free * maxTrayValue} '
          'its cells and the tray can reach',
        );
      }
    }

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
        if (!trayCanPlace(DieValue(value))) {
          errors.add('solution uses value $value, which the tray cannot give');
        }
        solutionCounts.update(value, (count) => count + 1, ifAbsent: () => 1);
      }

      if (solution.length != parMoves) {
        errors.add('parMoves is $parMoves, but the solution places ${solution.length}');
      }

      for (final entry in solutionCounts.entries) {
        final needed = entry.value;
        final stack = stackFor(DieValue(entry.key));
        final available = stack?.count;
        // Unlimited stacks always cover the solution; a limited stack must
        // hold every die the solution needs.
        if (available != null && available < needed) {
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

  /// Compact JSON, the same shape the section files use.
  Map<String, Object?> toJson() => {
    'id': int.tryParse(id) ?? id,
    'rows': rows,
    'cols': cols,
    if (holes.isNotEmpty)
      'holes': [
        for (final hole in holes) [hole.row, hole.col],
      ],
    if (lockedDice.isNotEmpty)
      'locked': [
        for (final entry in lockedDice.entries)
          {'r': entry.key.row, 'c': entry.key.col, 'v': entry.value.value.value},
      ],
    'clues': [for (final clue in clues) _clueJson(clue)],
    'tray': [for (final stack in tray) stack.toJson()],
    'moveLimit': moveLimit,
    'par': parMoves,
    if (tierName.isNotEmpty) 'tier': tierName,
    'solution': [
      for (final entry in solution.entries)
        {'r': entry.key.row, 'c': entry.key.col, 'v': entry.value},
    ],
    if (difficulty != 0) 'difficulty': difficulty,
    if (tags.isNotEmpty) 'tags': tags,
  };

  static Map<String, Object?> _clueJson(Clue clue) => {
    'id': clue.id,
    'side': clue.side.name,
    'line': clue.lineIndex,
    'target': clue.target,
    if (clue.isHidden) 'hidden': true,
  };

  factory LevelDefinition.fromJson(Map<String, Object?> json) {
    List<Map<String, Object?>> objects(Object? value) => [
      for (final entry in (value as List? ?? const []))
        entry as Map<String, Object?>,
    ];

    return LevelDefinition(
      id: '${json['id']}',
      rows: json['rows']! as int,
      cols: json['cols']! as int,
      holes: {
        for (final hole in (json['holes'] as List? ?? const []))
          Position((hole as List)[0]! as int, hole[1]! as int),
      },
      lockedDice: {
        for (final entry in (json['locked'] as List? ?? const []))
          Position(
            (entry as Map<String, Object?>)['r']! as int,
            entry['c']! as int,
          ): PlacedDie(
            value: DieValue(entry['v']! as int),
            isLocked: true,
          ),
      },
      clues: [for (final clue in objects(json['clues'])) _clueFromJson(clue)],
      tray: [for (final stack in objects(json['tray'])) TrayStack.fromJson(stack)],
      moveLimit: json['moveLimit'] as int? ?? json['moves'] as int?,
      parMoves: json['par']! as int,
      solution: {
        for (final entry in (json['solution'] as List? ?? const []))
          Position(
            (entry as Map<String, Object?>)['r']! as int,
            entry['c']! as int,
          ): entry['v']! as int,
      },
      tierName: (json['tier'] as String?) ?? '',
      difficulty: (json['difficulty'] as int?) ?? 0,
      tags: [
        for (final tag in (json['tags'] as List? ?? const [])) tag as String,
      ],
    );
  }

  static Clue _clueFromJson(Map<String, Object?> json) {
    if (json.containsKey('constraint')) return Clue.fromJson(json);
    final sideName = json['side'];
    ClueSide? side;
    for (final candidate in ClueSide.values) {
      if (candidate.name == sideName) side = candidate;
    }
    if (side == null) throw FormatException('Unknown clue side "$sideName"');
    return Clue(
      id: '${json['id']}',
      side: side,
      lineIndex: (json['line'] ?? json['lineIndex'])! as int,
      constraint: SumConstraint(json['target']! as int),
      isHidden: json['hidden'] as bool? ?? false,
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
    tierName,
    difficulty,
    tags,
  ];
}
