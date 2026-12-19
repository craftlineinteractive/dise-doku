import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/feedback/app_game_events.dart';
import '../../../core/feedback/game_events.dart';
import '../../../core/theme/app_durations.dart';
import '../../../core/time/clock_provider.dart';
import '../../levels/data/asset_level_repository.dart';
import '../../levels/data/generated_level_repository.dart';
import '../../levels/data/level_prewarmer.dart';
import '../../levels/domain/solver/hint_provider.dart';
import '../data/in_progress_store.dart';
import '../data/level_repository.dart';
import '../domain/domain.dart';
import 'clue_match_detector.dart';

/// Where the current level comes from. Override it in tests.
final Provider<LevelRepository> levelRepositoryProvider =
    Provider<LevelRepository>((ref) => GeneratedLevelRepository());

/// The game screen state: the real [GameState] plus UI-only fields.
class GameSessionState extends Equatable {
  const GameSessionState({
    this.levelNumber = 1,
    this.game,
    this.clues = const [],
    this.selectedValue,
    this.selectedIsDecoy = false,
    this.heldCell,
    this.hintCell,
    this.hintValue,
    this.hintIsRemoval = false,
    this.invalidCell,
    this.placedCell,
    this.hintsUsed = 0,
    this.clearUsedFree = false,
    this.level1TutorialActive = false,
    this.clearDecoysTutorialActive = false,
    this.attemptId = '',
    this.extraMovesUsed = false,
    this.actionsAccepted = 0,
    this.heartCharged = false,
    this.landTrigger = 0,
    this.shakeTrigger = 0,
    this.revealTrigger = 0,
    this.rejection,
    this.rejectionTrigger = 0,
  });

  final int levelNumber;

  /// Null until [GameController.start] has run for this route.
  final GameState? game;
  final List<ClueStatus> clues;

  final DieValue? selectedValue;
  final bool selectedIsDecoy;

  /// Die the player picked up on the board; the next empty cell moves it.
  final Position? heldCell;

  /// Cell the last hint points at, with the value to place there.
  final Position? hintCell;
  final int? hintValue;

  /// The hint asks for a die to come back, not for a placement.
  final bool hintIsRemoval;

  /// Cell that refused the last action, until the shake ends.
  final Position? invalidCell;
  final Position? placedCell;

  /// Hints used on this level attempt. The first one is free.
  final int hintsUsed;

  /// True once a free Clear Decoys use was spent on this attempt.
  final bool clearUsedFree;

  /// Tutorial overlay flags, saved with the game in progress.
  final bool level1TutorialActive;
  final bool clearDecoysTutorialActive;

  /// Stable id of this level attempt and whether its one extra-moves offer
  /// was used. Both persist with the saved game.
  final String attemptId;
  final bool extraMovesUsed;

  /// Accepted player actions in this attempt (0 = not started) and whether
  /// this attempt already cost a heart. Both persist with the saved game.
  final int actionsAccepted;
  final bool heartCharged;

  bool get canUseFreeHint => hintsUsed == 0;

  final int landTrigger;
  final int shakeTrigger;
  final int revealTrigger;

  /// The last refusal, with a counter so the page can toast it once.
  final RejectReason? rejection;
  final int rejectionTrigger;

  bool get isReady => game != null;

  GameSessionState copyWith({
    int? levelNumber,
    GameState? game,
    List<ClueStatus>? clues,
    DieValue? selectedValue,
    bool? selectedIsDecoy,
    bool clearSelection = false,
    Position? heldCell,
    bool clearHeld = false,
    Position? hintCell,
    int? hintValue,
    bool? hintIsRemoval,
    bool clearHint = false,
    Position? invalidCell,
    bool clearInvalid = false,
    Position? placedCell,
    bool clearPlaced = false,
    int? hintsUsed,
    bool? clearUsedFree,
    bool? level1TutorialActive,
    bool? clearDecoysTutorialActive,
    String? attemptId,
    bool? extraMovesUsed,
    int? actionsAccepted,
    bool? heartCharged,
    int? landTrigger,
    int? shakeTrigger,
    int? revealTrigger,
    RejectReason? rejection,
    bool clearRejection = false,
    int? rejectionTrigger,
  }) => GameSessionState(
    levelNumber: levelNumber ?? this.levelNumber,
    game: game ?? this.game,
    clues: clues ?? this.clues,
    selectedValue: clearSelection
        ? null
        : (selectedValue ?? this.selectedValue),
    selectedIsDecoy: clearSelection
        ? false
        : (selectedIsDecoy ?? this.selectedIsDecoy),
    heldCell: clearHeld ? null : (heldCell ?? this.heldCell),
    hintCell: clearHint ? null : (hintCell ?? this.hintCell),
    hintValue: clearHint ? null : (hintValue ?? this.hintValue),
    hintIsRemoval: clearHint ? false : (hintIsRemoval ?? this.hintIsRemoval),
    invalidCell: clearInvalid ? null : (invalidCell ?? this.invalidCell),
    placedCell: clearPlaced ? null : (placedCell ?? this.placedCell),
    hintsUsed: hintsUsed ?? this.hintsUsed,
    clearUsedFree: clearUsedFree ?? this.clearUsedFree,
    level1TutorialActive: level1TutorialActive ?? this.level1TutorialActive,
    clearDecoysTutorialActive:
        clearDecoysTutorialActive ?? this.clearDecoysTutorialActive,
    attemptId: attemptId ?? this.attemptId,
    extraMovesUsed: extraMovesUsed ?? this.extraMovesUsed,
    actionsAccepted: actionsAccepted ?? this.actionsAccepted,
    heartCharged: heartCharged ?? this.heartCharged,
    landTrigger: landTrigger ?? this.landTrigger,
    shakeTrigger: shakeTrigger ?? this.shakeTrigger,
    revealTrigger: revealTrigger ?? this.revealTrigger,
    rejection: clearRejection ? null : (rejection ?? this.rejection),
    rejectionTrigger: rejectionTrigger ?? this.rejectionTrigger,
  );

  @override
  List<Object?> get props => [
    levelNumber,
    game,
    clues,
    selectedValue,
    selectedIsDecoy,
    heldCell,
    hintCell,
    hintValue,
    hintIsRemoval,
    invalidCell,
    placedCell,
    hintsUsed,
    clearUsedFree,
    level1TutorialActive,
    clearDecoysTutorialActive,
    attemptId,
    extraMovesUsed,
    actionsAccepted,
    heartCharged,
    landTrigger,
    shakeTrigger,
    revealTrigger,
    rejection,
    rejectionTrigger,
  ];
}

/// Owns the running level. Every accepted action is saved (debounced) to the
/// game-in-progress file, and [start] restores a saved board for the same
/// level. Undo history is never restored.
class GameController extends Notifier<GameSessionState> {
  /// The game screen runs with neutral under-target lines: a half-built line
  /// stays calm, and only a line that went past its target turns red. The
  /// engine default stays the strict one, see `docs/game_rules.md`.
  static const GameEngine engine = GameEngine(
    rules: RuleSet(underTargetShowsMismatch: false),
  );

  /// True while a restart is loading a fresh board, so start does not resume.
  bool _skipResume = false;
  static int _attemptSequence = 0;

  String _newAttemptId() {
    final millis = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
    return '$millis-${_attemptSequence++}';
  }

  @override
  GameSessionState build() => const GameSessionState();

  InProgressStore get _store => ref.read(inProgressStoreProvider);
  GameEvents get _events => ref.read(gameEventsProvider);

  // ---- Lifecycle ----------------------------------------------------------

  /// Loads [levelNumber] and starts it, or resumes its saved board.
  ///
  /// Returns the resumed save, or null for a fresh board. A save for another
  /// level or a corrupt save is deleted.
  Future<InProgressGame?> start(int levelNumber) async {
    final repository = ref.read(levelRepositoryProvider);
    final skipResume = _skipResume;
    _skipResume = false;

    // A fresh session with no game: the page shows its loader until the
    // level is in.
    state = GameSessionState(levelNumber: levelNumber);

    final store = _store;
    final saved = skipResume ? null : await store.loadFor(levelNumber);

    LevelDefinition? level;
    if (repository is AssetLevelRepository) {
      final lookup = await repository.levelLookup(levelNumber);
      if (lookup is LevelFound) level = lookup.level;
    } else if (levelNumber >= 1 && levelNumber <= repository.levelCount) {
      level = repository.levelFor(levelNumber);
    }

    // A newer start owns the session now.
    if (!ref.mounted || state.levelNumber != levelNumber) return null;
    // Past the last level there is no board: the completed screen says so.
    if (level == null) return null;

    if (saved != null && saved.game.level.id != level.id) {
      // The level changed under an old save: start fresh.
      await store.delete();
    } else if (saved != null) {
      final restored = saved.gameWithoutHistory;
      state = state.copyWith(
        game: restored,
        clues: engine.evaluate(restored),
        hintsUsed: saved.freeHintUsed ? 1 : 0,
        clearUsedFree: saved.clearUsedFree,
        level1TutorialActive: saved.level1TutorialActive,
        clearDecoysTutorialActive: saved.clearDecoysTutorialActive,
        attemptId: saved.attemptId.isEmpty ? _newAttemptId() : saved.attemptId,
        extraMovesUsed: saved.extraMovesUsed,
        actionsAccepted: saved.actionsAccepted,
        heartCharged: saved.heartCharged,
      );
      _prewarm(repository, levelNumber);
      return saved;
    }

    final game = engine.newGame(level);
    state = state.copyWith(
      game: game,
      clues: engine.evaluate(game),
      attemptId: _newAttemptId(),
      extraMovesUsed: false,
      actionsAccepted: 0,
      heartCharged: false,
    );
    _prewarm(repository, levelNumber);
    return null;
  }

  void _prewarm(LevelRepository repository, int levelNumber) {
    // Make the next levels while the player thinks, so Next level is instant.
    if (repository is LevelPrewarmer) {
      (repository as LevelPrewarmer).prewarmFrom(levelNumber + 1, count: 3);
    }
  }

  /// Restart deletes the saved game and starts the same level fresh.
  Future<void> restart() async {
    await _store.delete();
    _skipResume = true;
    await start(state.levelNumber);
  }

  /// Deletes the saved game (win, lose, reset).
  Future<void> clearSaved() => _store.delete();

  /// Saves the current board through the write queue (debounced).
  void _persist() {
    final game = state.game;
    if (game == null || game.isOver) return;
    _store.save(
      InProgressGame(
        level: state.levelNumber,
        game: game,
        freeHintUsed: state.hintsUsed > 0,
        clearUsedFree: state.clearUsedFree,
        level1TutorialActive: state.level1TutorialActive,
        clearDecoysTutorialActive: state.clearDecoysTutorialActive,
        attemptId: state.attemptId,
        extraMovesUsed: state.extraMovesUsed,
        actionsAccepted: state.actionsAccepted,
        heartCharged: state.heartCharged,
      ),
    );
  }

  /// Marks the attempt as already charged (the lose path). Kept with the
  /// session; the saved game is deleted right after a loss.
  void markHeartCharged() {
    if (state.heartCharged) return;
    state = state.copyWith(heartCharged: true);
  }

  /// Remember whether a tutorial is on screen, for resume.
  void setTutorialFlags({
    required bool level1TutorialActive,
    required bool clearDecoysTutorialActive,
  }) {
    if (state.level1TutorialActive == level1TutorialActive &&
        state.clearDecoysTutorialActive == clearDecoysTutorialActive) {
      return;
    }
    state = state.copyWith(
      level1TutorialActive: level1TutorialActive,
      clearDecoysTutorialActive: clearDecoysTutorialActive,
    );
    _persist();
  }

  // ---- Taps ---------------------------------------------------------------

  void selectTray(DieValue value, {bool isDecoy = false}) {
    final game = state.game;
    if (game == null) return;
    if (state.selectedValue == value && state.selectedIsDecoy == isDecoy) {
      state = state.copyWith(clearSelection: true);
      return;
    }
    if (!game.trayCanPlace(value, isDecoy: isDecoy)) {
      _reject(null, RejectReason.noDiceLeft);
      return;
    }
    state = state.copyWith(
      selectedValue: value,
      selectedIsDecoy: isDecoy,
      clearHeld: true,
      clearHint: true,
    );
    _events.dieLifted();
  }

  void tapCell(int row, int col) {
    final game = state.game;
    if (game == null) return;
    final position = Position(row, col);
    final die = game.dieAt(position);

    if (die != null) {
      if (die.isHint) {
        _reject(position, RejectReason.hintDie, placement: true);
        return;
      }
      if (die.isLocked) {
        _reject(position, RejectReason.lockedDie, placement: true);
        return;
      }
      // A second tap on the die the player holds puts it back in the tray.
      if (state.heldCell == position) {
        final (next, result) = engine.removeToTray(game, position);
        _apply(next, result);
        return;
      }
      // A held or selected die dropped on this die replaces it in one action.
      final held = state.heldCell;
      if (held != null) {
        final (next, result) = engine.replaceMove(game, held, position);
        _apply(next, result);
        return;
      }
      final selected = state.selectedValue;
      if (selected != null) {
        final (next, result) = engine.replaceFromTray(
          game,
          selected,
          position,
          isDecoy: state.selectedIsDecoy,
        );
        _apply(next, result);
        return;
      }
      // First tap picks the die up; it grows until it is placed again.
      state = state.copyWith(
        heldCell: position,
        clearSelection: true,
        clearHint: true,
        clearInvalid: true,
        clearPlaced: true,
      );
      _events.dieLifted();
      return;
    }

    final held = state.heldCell;
    if (held != null) {
      final (next, result) = engine.replaceMove(game, held, position);
      _apply(next, result);
      return;
    }

    final value = state.selectedValue;
    if (value == null) return;
    final (next, result) = engine.replaceFromTray(
      game,
      value,
      position,
      isDecoy: state.selectedIsDecoy,
    );
    _apply(next, result);
  }

  /// Puts a lifted die down again without moving it. A cancelled drag and a
  /// paused app both end here, so no die stays in the air.
  void clearLift() {
    if (state.heldCell == null) return;
    state = state.copyWith(clearHeld: true);
  }

  // ---- Drag drops ---------------------------------------------------------

  /// A tray die is dropped on [at]. The engine decides if it may land, and
  /// replaces the die there when the cell is taken.
  void placeAt(DieValue value, Position at, {bool isDecoy = false}) {
    final game = state.game;
    if (game == null) return;
    final (next, result) = engine.replaceFromTray(
      game,
      value,
      at,
      isDecoy: isDecoy,
    );
    _apply(next, result);
  }

  /// A board die is dropped on [to].
  void moveTo(Position from, Position to) {
    final game = state.game;
    if (game == null) return;
    final (next, result) = engine.replaceMove(game, from, to);
    _apply(next, result);
  }

  /// A board die is dropped on the tray.
  void removeAt(Position at) {
    final game = state.game;
    if (game == null || game.dieAt(at) == null) return;
    final (next, result) = engine.removeToTray(game, at);
    _apply(next, result);
  }

  // ---- Boosters -----------------------------------------------------------

  /// The first hint of a level attempt is free and applies at once. A later
  /// hint needs the rewarded ad, so this call refuses it; see
  /// [useHintAfterReward].
  bool useHint() {
    if (!state.canUseFreeHint) return false;
    return _applyHint();
  }

  /// The rewarded ad finished: apply a hint even when the free one is spent.
  bool useHintAfterReward() => _applyHint();

  bool _applyHint() {
    final game = state.game;
    if (game == null) return false;
    final plan = HintProvider.plan(game);
    if (plan == null) {
      _reject(null, RejectReason.noHintAvailable);
      return false;
    }
    final (next, result) = engine.placeHint(
      game,
      plan.position,
      DieValue(plan.value),
      returned: plan.returned,
    );
    if (result is Rejected) {
      _reject(null, result.reason);
      return false;
    }
    _apply(next, result);
    // The ring stays on the hinted cell until the player acts again.
    state = state.copyWith(
      hintsUsed: state.hintsUsed + 1,
      hintCell: plan.position,
      hintValue: plan.value,
      hintIsRemoval: plan.returned != null,
    );
    _persist();
    return true;
  }

  bool useUndo() {
    final game = state.game;
    if (game == null) return false;
    final (next, result) = engine.undo(game);
    if (result is Undone) {
      state = state.copyWith(
        game: next,
        clues: engine.evaluate(next),
        actionsAccepted: state.actionsAccepted + 1,
        landTrigger: state.landTrigger + 1,
        clearHint: true,
        clearPlaced: true,
        clearInvalid: true,
        clearHeld: true,
      );
      _persist();
      _events.undoUsed();
      return true;
    }
    _reject(null, _reasonOf(result));
    return false;
  }

  /// Clear Decoys. [free] uses the first-ever free allowance when it is still
  /// unspent on this attempt.
  bool useClearDecoys({bool free = false}) {
    final game = state.game;
    if (game == null) return false;
    final useFree = free && !state.clearUsedFree;
    final (next, result) = engine.clearDecoys(game, useFreeAllowance: useFree);
    if (result is DecoysCleared) {
      final usedFree = result.usedFreeAllowance;
      state = state.copyWith(clearUsedFree: state.clearUsedFree || usedFree);
      _apply(next, result);
      _events.clearDecoysUsed();
      return true;
    }
    _reject(null, _reasonOf(result));
    return false;
  }

  bool useReveal() {
    final game = state.game;
    if (game == null) return false;
    final (next, result) = engine.reveal(game);
    if (result is Revealed) {
      _apply(next, result);
      return true;
    }
    _reject(null, _reasonOf(result));
    return false;
  }

  /// The rewarded ad finished: restore the lost board with 3 extra moves.
  /// Allowed only once per level attempt. Saves the revived game at once.
  bool useExtraMoves() {
    final game = state.game;
    if (game == null || !game.isLost || state.extraMovesUsed) return false;
    final (next, result) = engine.addMoves(game, 3);
    if (result is! MovesAdded) return false;
    state = state.copyWith(
      game: next,
      clues: engine.evaluate(next),
      extraMovesUsed: true,
      actionsAccepted: state.actionsAccepted + 1,
      heartCharged: false,
      clearSelection: true,
      clearHeld: true,
      clearHint: true,
      clearPlaced: true,
      clearInvalid: true,
    );
    _persist();
    return true;
  }

  // ---- Debug (debug builds only) -----------------------------------------

  /// Plays the stored solution. Debug builds only.
  void debugSolve() {
    final start = state.game;
    if (start == null) return;
    var game = start;
    // Only the cells of the solution take a die; the rest stay empty (R1).
    for (final entry in start.level.solution.entries) {
      if (game.isOver) break;
      if (game.dieAt(entry.key) != null) continue;
      final (next, result) = engine.placeFromTray(
        game,
        DieValue(entry.value),
        entry.key,
      );
      if (result is Placed) game = next;
    }
    state = state.copyWith(
      game: game,
      clues: engine.evaluate(game),
      landTrigger: state.landTrigger + 1,
      clearPlaced: true,
      clearInvalid: true,
      clearHint: true,
      clearHeld: true,
    );
  }

  /// Spends every move on legal taps. Debug builds only.
  void debugExpendMoves() {
    final start = state.game;
    if (start == null) return;
    if (start.level.moveLimit == null) return;

    Position? first;
    Position? second;
    for (final position in start.level.emptyPositions) {
      if (start.dieAt(position) != null) continue;
      if (first == null) {
        first = position;
        continue;
      }
      if (second == null) {
        second = position;
        break;
      }
    }
    if (first == null || second == null) return;

    DieValue? value;
    var isDecoy = false;
    for (final stack in start.tray) {
      if (stack.hasLeft) {
        value = stack.value;
        isDecoy = stack.isDecoy;
        break;
      }
    }
    if (value == null) return;

    final (placed, result) = engine.placeFromTray(
      start,
      value,
      first,
      isDecoy: isDecoy,
    );
    if (result is! Placed) return;
    var game = placed;

    var from = first;
    var to = second;
    while (!game.isOver) {
      final (moved, moveResult) = engine.moveDie(game, from, to);
      if (moveResult is! Moved) break;
      game = moved;
      final swap = from;
      from = to;
      to = swap;
    }

    state = state.copyWith(
      game: game,
      clues: engine.evaluate(game),
      clearPlaced: true,
      clearInvalid: true,
      clearHint: true,
    );
  }

  // ---- Internals ----------------------------------------------------------

  void _apply(GameState next, ActionResult result) {
    if (result is Rejected) {
      _reject(null, result.reason, placement: true);
      return;
    }

    final placed = switch (result) {
      Placed(:final position) => position,
      Moved(:final to) => to,
      Replaced(:final position) => position,
      Hinted(:final position) => position,
      _ => null,
    };
    final selected = state.selectedValue;
    final keep =
        selected != null &&
        next.trayCanPlace(selected, isDecoy: state.selectedIsDecoy);
    final beforeClues = state.clues;
    final nextClues = engine.evaluate(next);

    state = state.copyWith(
      game: next,
      clues: nextClues,
      actionsAccepted: state.actionsAccepted + 1,
      placedCell: placed,
      clearPlaced: placed == null,
      landTrigger: placed != null ? state.landTrigger + 1 : state.landTrigger,
      clearInvalid: true,
      clearHint: true,
      selectedValue: keep ? selected : null,
      clearSelection: !keep,
      clearHeld: true,
      revealTrigger: result is Revealed
          ? state.revealTrigger + 1
          : state.revealTrigger,
    );
    _persist();
    if (result is Placed || result is Moved || result is Replaced) {
      _events.dieDropped();
      if (ClueMatchDetector.becameMatched(beforeClues, nextClues)) {
        _events.clueMatched();
      }
    } else if (result is Hinted) {
      _events.hintPlaced();
    } else if (result is Revealed) {
      _events.revealUsed();
    } else if (result is Removed) {
      _events.dieReturnedToTray();
    }
  }

  void _reject(Position? cell, RejectReason reason, {bool placement = false}) {
    state = state.copyWith(
      invalidCell: cell,
      clearInvalid: cell == null,
      shakeTrigger: state.shakeTrigger + 1,
      rejection: reason,
      rejectionTrigger: state.rejectionTrigger + 1,
    );
    if (placement) _events.placeRejected();
    if (cell == null) return;
    final target = cell;
    Future<void>.delayed(AppDurations.slow, () {
      if (!ref.mounted) return;
      if (state.invalidCell == target) {
        state = state.copyWith(clearInvalid: true);
      }
    });
  }

  RejectReason _reasonOf(ActionResult result) =>
      result is Rejected ? result.reason : RejectReason.gameOver;
}

final NotifierProvider<GameController, GameSessionState>
gameControllerProvider = NotifierProvider<GameController, GameSessionState>(
  GameController.new,
);
