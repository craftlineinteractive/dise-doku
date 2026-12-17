import '../models/action_result.dart';
import '../models/clue.dart';
import '../models/clue_status.dart';
import '../models/die_value.dart';
import '../models/game_state.dart';
import '../models/level_definition.dart';
import '../models/placed_die.dart';
import '../models/position.dart';
import '../models/rule_set.dart';
import '../models/tray_stack.dart';
import 'line_sums.dart';

/// The rules engine. Every method is pure: it reads a [GameState] and returns
/// a new state together with an [ActionResult]. A rejected action returns the
/// same state, so a caller can check identity or the result type.
class GameEngine {
  const GameEngine({this.rules = const RuleSet()});

  final RuleSet rules;

  // ---- Lifecycle ----------------------------------------------------------

  /// A fresh level: locked givens on the board, the tray full, no moves used.
  /// Throws [LevelException] when the level is malformed.
  GameState newGame(LevelDefinition level) {
    level.validate();
    return _withStatus(
      GameState(level: level, dice: level.lockedDice, tray: level.tray),
    );
  }

  // ---- Actions ------------------------------------------------------------

  /// Takes one die of [value] from the tray and puts it on [position].
  (GameState, ActionResult) placeFromTray(
    GameState state,
    DieValue value,
    Position position, {
    bool isDecoy = false,
  }) {
    if (state.isOver) return _reject(state, RejectReason.gameOver);

    final reason = _targetReject(state.level, state.dice, position);
    if (reason != null) return _reject(state, reason);

    if (!state.trayCanPlace(value, isDecoy: isDecoy)) {
      return _reject(state, RejectReason.noDiceLeft);
    }
    if (rules.placementCostsMove && _isOutOfMoves(state)) {
      return _reject(state, RejectReason.outOfMoves);
    }

    final dice = Map<Position, PlacedDie>.of(state.dice)
      ..[position] = PlacedDie(value: value, isDecoy: isDecoy);
    final tray = _changeTray(state.tray, value, isDecoy, -1);
    final next = _commit(
      state,
      dice: dice,
      tray: tray,
      cost: rules.placementCostsMove ? 1 : 0,
    );
    return (next, Placed(position, value, isDecoy: isDecoy));
  }

  /// Moves the die on [from] to the empty cell [to].
  (GameState, ActionResult) moveDie(
    GameState state,
    Position from,
    Position to,
  ) {
    if (state.isOver) return _reject(state, RejectReason.gameOver);

    final die = state.dice[from];
    if (die == null) return _reject(state, RejectReason.emptyCell);
    if (die.isHint) return _reject(state, RejectReason.hintDie);
    if (die.isLocked && !rules.lockedDiceCanMove) {
      return _reject(state, RejectReason.lockedDie);
    }
    if (from == to) return _reject(state, RejectReason.sameCell);

    final reason = _targetReject(state.level, state.dice, to);
    if (reason != null) return _reject(state, reason);
    if (rules.moveCostsMove && _isOutOfMoves(state)) {
      return _reject(state, RejectReason.outOfMoves);
    }

    final dice = Map<Position, PlacedDie>.of(state.dice)
      ..remove(from)
      ..[to] = die;
    final next = _commit(
      state,
      dice: dice,
      tray: state.tray,
      cost: rules.moveCostsMove ? 1 : 0,
    );
    return (next, Moved(from, to, die.value));
  }

  /// Puts the die on [position] back in the tray.
  (GameState, ActionResult) removeToTray(GameState state, Position position) {
    if (state.isOver) return _reject(state, RejectReason.gameOver);

    final die = state.dice[position];
    if (die == null) return _reject(state, RejectReason.emptyCell);
    if (die.isHint) return _reject(state, RejectReason.hintDie);
    if (die.isLocked && !rules.lockedDiceCanMove) {
      return _reject(state, RejectReason.lockedDie);
    }
    if (rules.removalCostsMove && _isOutOfMoves(state)) {
      return _reject(state, RejectReason.outOfMoves);
    }

    final dice = Map<Position, PlacedDie>.of(state.dice)..remove(position);
    final tray = _changeTray(state.tray, die.value, die.isDecoy, 1);
    final next = _commit(
      state,
      dice: dice,
      tray: tray,
      cost: rules.removalCostsMove ? 1 : 0,
    );
    return (next, Removed(position, die.value, isDecoy: die.isDecoy));
  }

  /// Drops [value] from the tray on the die at [position]. The die that was
  /// there goes back to the tray: one action, one undo step. An empty cell is a
  /// plain placement, so the tap and drag paths can always call this.
  (GameState, ActionResult) replaceFromTray(
    GameState state,
    DieValue value,
    Position position, {
    bool isDecoy = false,
  }) {
    if (state.isOver) return _reject(state, RejectReason.gameOver);
    if (!state.level.isInside(position)) {
      return _reject(state, RejectReason.outOfBounds);
    }
    if (state.level.isHole(position)) return _reject(state, RejectReason.hole);

    final old = state.dice[position];
    if (old == null) {
      return placeFromTray(state, value, position, isDecoy: isDecoy);
    }
    if (old.isHint) return _reject(state, RejectReason.hintDie);
    if (old.isLocked && !rules.lockedDiceCanMove) {
      return _reject(state, RejectReason.lockedCell);
    }
    if (old.isDecoy) {
      // A decoy is a normal die for the player: it goes back to its own stack.
    }
    if (!state.trayCanPlace(value, isDecoy: isDecoy)) {
      return _reject(state, RejectReason.noDiceLeft);
    }
    if (rules.replaceCostsMoves && _isOutOfMoves(state)) {
      return _reject(state, RejectReason.outOfMoves);
    }

    var tray = _changeTray(state.tray, old.value, old.isDecoy, 1);
    tray = _changeTray(tray, value, isDecoy, -1);
    final dice = Map<Position, PlacedDie>.of(state.dice)
      ..[position] = PlacedDie(value: value, isDecoy: isDecoy);
    final next = _commit(
      state,
      dice: dice,
      tray: tray,
      cost: rules.replaceCostsMoves ? 1 : 0,
    );
    return (next, Replaced(position, value, old.value));
  }

  /// Moves the die on [from] onto the die at [to]. The die that was there goes
  /// back to the tray, and the origin cell becomes empty.
  (GameState, ActionResult) replaceMove(
    GameState state,
    Position from,
    Position to,
  ) {
    if (state.isOver) return _reject(state, RejectReason.gameOver);
    if (!state.level.isInside(to) || !state.level.isInside(from)) {
      return _reject(state, RejectReason.outOfBounds);
    }
    if (state.level.isHole(to) || state.level.isHole(from)) {
      return _reject(state, RejectReason.hole);
    }
    if (from == to) return _reject(state, RejectReason.sameCell);

    final moving = state.dice[from];
    if (moving == null) return _reject(state, RejectReason.emptyCell);
    if (moving.isHint) return _reject(state, RejectReason.hintDie);
    if (moving.isLocked && !rules.lockedDiceCanMove) {
      return _reject(state, RejectReason.lockedDie);
    }

    final old = state.dice[to];
    if (old == null) return moveDie(state, from, to);
    if (old.isHint) return _reject(state, RejectReason.hintDie);
    if (old.isLocked && !rules.lockedDiceCanMove) {
      return _reject(state, RejectReason.lockedCell);
    }
    if (rules.replaceCostsMoves && _isOutOfMoves(state)) {
      return _reject(state, RejectReason.outOfMoves);
    }

    final tray = _changeTray(state.tray, old.value, old.isDecoy, 1);
    final dice = Map<Position, PlacedDie>.of(state.dice)
      ..remove(from)
      ..[to] = moving;
    final next = _commit(
      state,
      dice: dice,
      tray: tray,
      cost: rules.replaceCostsMoves ? 1 : 0,
    );
    return (next, Replaced(to, moving.value, old.value, from: from));
  }

  /// Puts one hint die on [position]. The hint spends no move, clears the undo
  /// history, and takes its die from the tray stack; when that stack is used up
  /// it takes a player die of that value back off the board instead.
  (GameState, ActionResult) placeHint(
    GameState state,
    Position position,
    DieValue value, {
    Position? returned,
  }) {
    if (state.isOver) return _reject(state, RejectReason.gameOver);
    if (!state.level.isInside(position)) {
      return _reject(state, RejectReason.outOfBounds);
    }
    if (state.level.isHole(position)) return _reject(state, RejectReason.hole);

    final existing = state.dice[position];
    if (existing != null && existing.isFixed) {
      return _reject(
        state,
        existing.isHint ? RejectReason.hintDie : RejectReason.lockedCell,
      );
    }

    final dice = Map<Position, PlacedDie>.of(state.dice);
    var tray = state.tray;
    var sentBack = returned;

    if (returned != null) {
      final back = dice.remove(returned);
      if (back == null) return _reject(state, RejectReason.emptyCell);
      tray = _changeTray(tray, back.value, back.isDecoy, 1);
    }
    if (existing != null) {
      tray = _changeTray(tray, existing.value, existing.isDecoy, 1);
      sentBack = position;
    }

    if (!_hasTrayDie(tray, value)) {
      final source = _playerDieOfValue(dice, value, skip: position);
      if (source == null) return _reject(state, RejectReason.noDiceLeft);
      final taken = dice.remove(source)!;
      tray = _changeTray(tray, taken.value, taken.isDecoy, 1);
      sentBack ??= source;
    }
    tray = _changeTray(tray, value, false, -1);

    dice[position] = PlacedDie(value: value, isHint: true);
    final next = _commit(
      state,
      dice: dice,
      tray: tray,
      clearHistory: true,
    );
    return (next, Hinted(position, value, returned: sentBack));
  }

  /// Steps back one action. The move count goes back to the snapshot value when
  /// [RuleSet.undoRefundsMove] is on.
  (GameState, ActionResult) undo(GameState state) {
    if (state.history.isEmpty) {
      return _reject(state, RejectReason.nothingToUndo);
    }

    final snapshot = state.history.last;
    final history = state.history.sublist(0, state.history.length - 1);
    final movesUsed = rules.undoRefundsMove
        ? snapshot.movesUsed
        : state.movesUsed;
    final next = _withStatus(
      GameState(
        level: state.level,
        dice: snapshot.dice,
        tray: snapshot.tray,
        movesUsed: movesUsed,
        bonusMoves: state.bonusMoves,
        revealedClueIds: state.revealedClueIds,
        history: history,
      ),
    );
    return (next, Undone(movesRestored: state.movesUsed - movesUsed));
  }

  /// Grants [n] extra moves to a lost level: movesLeft becomes [n], status
  /// returns to playing, and the undo history is cleared as a barrier.
  (GameState, ActionResult) addMoves(GameState state, int n) {
    if (n <= 0 || state.level.moveLimit == null || !state.isLost) {
      return _reject(state, RejectReason.cannotAddMoves);
    }
    final next = _withStatus(
      state.copyWith(
        bonusMoves: state.bonusMoves + n,
        history: const [],
      ),
    );
    return (next, MovesAdded(n));
  }

  /// Suggests one value of the stored solution that is not on the board yet.
  /// The suggested value is always still in the tray.
  (GameState, ActionResult) hint(GameState state) {
    if (state.isOver) return _reject(state, RejectReason.gameOver);

    final positions = state.level.solution.keys.toList()..sort();
    for (final position in positions) {
      final raw = state.level.solution[position];
      if (raw == null) continue;
      final value = DieValue(raw);
      if (state.dice.containsKey(position)) continue;
      if (!state.trayCanPlace(value)) continue;
      return (state, Hinted(position, value));
    }
    return _reject(state, RejectReason.noHintAvailable);
  }

  /// Removes every decoy from the board and the tray. Costs no move and clears
  /// the undo history. [useFreeAllowance] reports back in the result, so the
  /// controller knows whether it still has to spend inventory.
  (GameState, ActionResult) clearDecoys(
    GameState state, {
    bool useFreeAllowance = false,
  }) {
    if (state.isOver) return _reject(state, RejectReason.gameOver);

    final dice = <Position, PlacedDie>{
      for (final entry in state.dice.entries)
        if (!entry.value.isDecoy) entry.key: entry.value,
    };
    var removed = state.dice.length - dice.length;
    final tray = <TrayStack>[];
    for (final stack in state.tray) {
      if (!stack.isDecoy) {
        tray.add(stack);
        continue;
      }
      removed += stack.count ?? 0;
      tray.add(stack.withCount(0));
    }
    if (removed == 0) return _reject(state, RejectReason.noDecoys);

    final next = _commit(
      state,
      dice: dice,
      tray: tray,
      clearHistory: true,
    );
    return (
      next,
      DecoysCleared(removed, usedFreeAllowance: useFreeAllowance),
    );
  }

  /// Flips a hidden clue to its real target. Costs no move.
  (GameState, ActionResult) reveal(GameState state, {String? clueId}) {
    if (state.isOver) return _reject(state, RejectReason.gameOver);

    final hidden = [
      for (final clue in state.level.clues)
        if (clue.isHidden && !state.revealedClueIds.contains(clue.id)) clue,
    ];
    if (hidden.isEmpty) return _reject(state, RejectReason.nothingHidden);

    final List<Clue> targets;
    if (clueId != null) {
      final match = [
        for (final clue in hidden)
          if (clue.id == clueId) clue,
      ];
      if (match.isEmpty) return _reject(state, RejectReason.unknownClue);
      targets = [match.first];
    } else if (rules.revealAllHidden) {
      targets = hidden;
    } else {
      targets = [hidden.first];
    }

    final revealed = {
      ...state.revealedClueIds,
      for (final clue in targets) clue.id,
    };
    final next = _commit(
      state,
      dice: state.dice,
      tray: state.tray,
      revealedClueIds: revealed,
    );
    return (next, Revealed([for (final clue in targets) clue.id]));
  }

  // ---- Reading ------------------------------------------------------------

  /// One status per clue, in level order.
  List<ClueStatus> evaluate(GameState state) {
    final sums = LineSums.of(
      state.level,
      state.dice,
      countDecoys: rules.decoysCountInSums,
    );
    return [
      for (final clue in state.level.clues)
        ClueStatus(
          clue: clue,
          current: sums.sumFor(clue.side, clue.lineIndex),
          progress: _progressFor(state, clue),
          isRevealed: state.revealedClueIds.contains(clue.id),
        ),
    ];
  }

  bool isWon(GameState state) => _allMatched(state);

  bool isLost(GameState state) =>
      !_allMatched(state) &&
      rules.loseWhenMovesRunOut &&
      _isOutOfMoves(state);

  /// True only when the level has a limit and it is used up. A level with
  /// unlimited moves can never run out.
  bool _isOutOfMoves(GameState state) {
    final left = state.movesLeft;
    return left != null && left <= 0;
  }

  // ---- Internals ----------------------------------------------------------

  (GameState, ActionResult) _reject(GameState state, RejectReason reason) =>
      (state, Rejected(reason));

  RejectReason? _targetReject(
    LevelDefinition level,
    Map<Position, PlacedDie> dice,
    Position position,
  ) {
    if (!level.isInside(position)) return RejectReason.outOfBounds;
    if (level.isHole(position)) return RejectReason.hole;
    final die = dice[position];
    if (die != null) {
      if (die.isHint) return RejectReason.hintDie;
      return die.isLocked ? RejectReason.lockedCell : RejectReason.occupied;
    }
    return null;
  }

  bool _hasTrayDie(List<TrayStack> tray, DieValue value) {
    for (final stack in tray) {
      if (stack.value == value && !stack.isDecoy && stack.hasLeft) return true;
    }
    return false;
  }

  /// A player die of [value] on the board, for a hint that must reuse it.
  Position? _playerDieOfValue(
    Map<Position, PlacedDie> dice,
    DieValue value, {
    Position? skip,
  }) {
    final positions = dice.keys.toList()..sort();
    for (final position in positions) {
      if (position == skip) continue;
      final die = dice[position]!;
      if (die.isFixed) continue;
      if (die.value == value) return position;
    }
    return null;
  }

  /// Builds the next state, pushes a snapshot and recomputes the status.
  GameState _commit(
    GameState state, {
    required Map<Position, PlacedDie> dice,
    required List<TrayStack> tray,
    int cost = 0,
    Set<String>? revealedClueIds,
    bool clearHistory = false,
  }) {
    // A hint or a Clear Decoys moves every die on the board: no snapshot may
    // walk back across it.
    final history = clearHistory
        ? <GameSnapshot>[]
        : [
            ...state.history,
            GameSnapshot(
              dice: state.dice,
              tray: state.tray,
              movesUsed: state.movesUsed,
            ),
          ];
    final limit = rules.undoLimit;
    final trimmed = history.length > limit
        ? history.sublist(history.length - limit)
        : history;
    return _withStatus(
      GameState(
        level: state.level,
        dice: dice,
        tray: tray,
        movesUsed: state.movesUsed + cost,
        bonusMoves: state.bonusMoves,
        revealedClueIds: revealedClueIds ?? state.revealedClueIds,
        history: trimmed,
      ),
    );
  }

  GameState _withStatus(GameState state) {
    final GameStatus status;
    if (_allMatched(state)) {
      status = GameStatus.won;
    } else if (rules.loseWhenMovesRunOut && _isOutOfMoves(state)) {
      status = GameStatus.lost;
    } else {
      status = GameStatus.playing;
    }
    if (status == state.status) return state;
    return state.copyWith(status: status);
  }

  bool _allMatched(GameState state) {
    for (final clue in state.level.clues) {
      if (!clue.constraint.isSatisfied(
        _lineValues(state, clue.side, clue.lineIndex),
      )) {
        return false;
      }
    }
    return true;
  }

  ClueProgress _progressFor(GameState state, Clue clue) {
    final values = _lineValues(state, clue.side, clue.lineIndex);
    if (clue.constraint.isSatisfied(values)) return ClueProgress.matched;
    if (values.isEmpty) return ClueProgress.pending;

    // Relaxed mode: only a line that went past its target is a problem.
    if (!rules.underTargetShowsMismatch) {
      final target = clue.target;
      final sum = values.fold(0, (total, value) => total + value);
      if (target != null && sum < target) return ClueProgress.pending;
    }
    return ClueProgress.mismatch;
  }

  /// The values that count in one line, empty cells left out.
  List<int> _lineValues(GameState state, ClueSide side, int lineIndex) {
    final values = <int>[];
    for (final position in state.level.linePositions(side, lineIndex)) {
      final die = state.dice[position];
      if (die == null) continue;
      if (!rules.decoysCountInSums && die.isDecoy) continue;
      values.add(die.value.value);
    }
    return values;
  }

  List<TrayStack> _changeTray(
    List<TrayStack> tray,
    DieValue value,
    bool isDecoy,
    int delta,
  ) {
    final out = <TrayStack>[];
    var found = false;
    for (final stack in tray) {
      if (stack.value == value && stack.isDecoy == isDecoy) {
        found = true;
        // An unlimited stack never changes: the die goes straight back.
        out.add(
          stack.isUnlimited
              ? stack
              : stack.withCount(stack.count! + delta),
        );
      } else {
        out.add(stack);
      }
    }
    if (!found && delta > 0) {
      out.add(TrayStack(value: value, count: delta, isDecoy: isDecoy));
    }
    return out;
  }
}
