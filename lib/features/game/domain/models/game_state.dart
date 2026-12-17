import 'package:equatable/equatable.dart';

import 'die_value.dart';
import 'level_definition.dart';
import 'placed_die.dart';
import 'position.dart';
import 'tray_stack.dart';

/// Playing, done, or out of moves.
enum GameStatus { playing, won, lost }

/// The part of a [GameState] that undo restores.
class GameSnapshot extends Equatable {
  GameSnapshot({
    required Map<Position, PlacedDie> dice,
    required List<TrayStack> tray,
    required this.movesUsed,
  }) : dice = Map.unmodifiable(dice),
       tray = List.unmodifiable(tray);

  final Map<Position, PlacedDie> dice;
  final List<TrayStack> tray;
  final int movesUsed;

  Map<String, Object?> toJson() => {
    'dice': [for (final entry in dice.entries) _dieJson(entry.key, entry.value)],
    'tray': [for (final stack in tray) stack.toJson()],
    'movesUsed': movesUsed,
  };

  static Map<String, Object?> _dieJson(Position position, PlacedDie die) => {
    'r': position.row,
    'c': position.col,
    'v': die.value.value,
    if (die.isLocked) 'l': true,
    if (die.isHint) 'h': true,
    if (die.isDecoy) 'd': true,
  };

  static PlacedDie _dieFromJson(Map<String, Object?> json) => PlacedDie(
    value: DieValue(json['v']! as int),
    isLocked: json['l'] as bool? ?? false,
    isHint: json['h'] as bool? ?? false,
    isDecoy: json['d'] as bool? ?? false,
  );

  static Position _positionFromJson(Map<String, Object?> json) =>
      Position(json['r']! as int, json['c']! as int);

  factory GameSnapshot.fromJson(Map<String, Object?> json) {
    final diceEntries = (json['dice'] as List? ?? const []);
    final trayEntries = (json['tray'] as List? ?? const []);
    return GameSnapshot(
      dice: {
        for (final entry in diceEntries)
          _positionFromJson(entry as Map<String, Object?>):
              _dieFromJson(entry),
      },
      tray: [
        for (final entry in trayEntries)
          TrayStack.fromJson(entry as Map<String, Object?>),
      ],
      movesUsed: json['movesUsed']! as int,
    );
  }

  @override
  List<Object?> get props => [dice, tray, movesUsed];
}

/// Everything the engine reads and writes. Immutable: every action returns a
/// new state. [history] holds the snapshots undo walks back through.
class GameState extends Equatable {
  GameState({
    required this.level,
    required Map<Position, PlacedDie> dice,
    required List<TrayStack> tray,
    this.movesUsed = 0,
    this.bonusMoves = 0,
    Set<String> revealedClueIds = const {},
    List<GameSnapshot> history = const [],
    this.status = GameStatus.playing,
  }) : dice = Map.unmodifiable(dice),
       tray = List.unmodifiable(tray),
       revealedClueIds = Set.unmodifiable(revealedClueIds),
       history = List.unmodifiable(history);

  final LevelDefinition level;
  final Map<Position, PlacedDie> dice;
  final List<TrayStack> tray;
  final int movesUsed;

  /// Extra moves granted by a rewarded ad after a loss. Kept in the save so
  /// a restored game keeps its remaining moves.
  final int bonusMoves;
  final Set<String> revealedClueIds;
  final List<GameSnapshot> history;
  final GameStatus status;

  /// Moves left, or null when the level has no move limit.
  int? get movesLeft {
    final limit = level.moveLimit;
    return limit == null ? null : limit - movesUsed + bonusMoves;
  }

  /// True when the level has no move limit, so the player can never lose on
  /// moves. The UI shows an infinity chip instead of a number.
  bool get isUnlimitedMoves => level.moveLimit == null;

  bool get isOver => status != GameStatus.playing;

  bool get isWon => status == GameStatus.won;

  bool get isLost => status == GameStatus.lost;

  bool get canUndo => history.isNotEmpty;

  PlacedDie? dieAt(Position position) => dice[position];

  /// Dice left of [value], or null when the palette stack is unlimited.
  int? trayCount(DieValue value, {bool isDecoy = false}) {
    for (final stack in tray) {
      if (stack.value == value && stack.isDecoy == isDecoy) return stack.count;
    }
    return 0;
  }

  /// True when the palette holds [value] and a die of it is still available.
  bool trayCanPlace(DieValue value, {bool isDecoy = false}) {
    for (final stack in tray) {
      if (stack.value == value && stack.isDecoy == isDecoy) return stack.hasLeft;
    }
    return false;
  }

  bool get hasDecoys =>
      dice.values.any((die) => die.isDecoy) ||
      tray.any((stack) => stack.isDecoy && stack.hasLeft);

  bool get hasHiddenClues => level.clues.any(
    (clue) => clue.isHidden && !revealedClueIds.contains(clue.id),
  );

  GameState copyWith({
    Map<Position, PlacedDie>? dice,
    List<TrayStack>? tray,
    int? movesUsed,
    int? bonusMoves,
    Set<String>? revealedClueIds,
    List<GameSnapshot>? history,
    GameStatus? status,
  }) => GameState(
    level: level,
    dice: dice ?? this.dice,
    tray: tray ?? this.tray,
    movesUsed: movesUsed ?? this.movesUsed,
    bonusMoves: bonusMoves ?? this.bonusMoves,
    revealedClueIds: revealedClueIds ?? this.revealedClueIds,
    history: history ?? this.history,
    status: status ?? this.status,
  );

  Map<String, Object?> toJson() => {
    'schemaVersion': LevelDefinition.schemaVersion,
    'level': level.toJson(),
    'dice': [for (final entry in dice.entries) GameSnapshot._dieJson(entry.key, entry.value)],
    'tray': [for (final stack in tray) stack.toJson()],
    'movesUsed': movesUsed,
    'bonusMoves': bonusMoves,
    'revealedClueIds': revealedClueIds.toList(),
    'history': [for (final snapshot in history) snapshot.toJson()],
    'status': status.name,
  };

  factory GameState.fromJson(Map<String, Object?> json) {
    final version = json['schemaVersion'] as int? ?? LevelDefinition.schemaVersion;
    if (version != LevelDefinition.schemaVersion) {
      throw FormatException(
        'Game state schema $version, expected ${LevelDefinition.schemaVersion}',
      );
    }
    final diceEntries = (json['dice'] as List? ?? const []);
    final trayEntries = (json['tray'] as List? ?? const []);
    final historyEntries = (json['history'] as List? ?? const []);
    final statusName = json['status'];
    var status = GameStatus.playing;
    for (final candidate in GameStatus.values) {
      if (candidate.name == statusName) status = candidate;
    }
    return GameState(
      level: LevelDefinition.fromJson(
        json['level']! as Map<String, Object?>,
      ),
      dice: {
        for (final entry in diceEntries)
          GameSnapshot._positionFromJson(entry as Map<String, Object?>):
              GameSnapshot._dieFromJson(entry),
      },
      tray: [
        for (final entry in trayEntries)
          TrayStack.fromJson(entry as Map<String, Object?>),
      ],
      movesUsed: json['movesUsed']! as int,
      bonusMoves: json['bonusMoves'] as int? ?? 0,
      revealedClueIds: {
        for (final id in (json['revealedClueIds'] as List? ?? const []))
          id as String,
      },
      history: [
        for (final entry in historyEntries)
          GameSnapshot.fromJson(entry as Map<String, Object?>),
      ],
      status: status,
    );
  }

  @override
  List<Object?> get props => [
    level,
    dice,
    tray,
    movesUsed,
    bonusMoves,
    revealedClueIds,
    history,
    status,
  ];
}
