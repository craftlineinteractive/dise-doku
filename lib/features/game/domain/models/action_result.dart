import 'package:equatable/equatable.dart';

import 'die_value.dart';
import 'position.dart';

/// Why the engine refused an action.
enum RejectReason {
  /// The position is outside the grid.
  outOfBounds,

  /// The position is a hole.
  hole,

  /// Another die is already there.
  occupied,

  /// A locked given is in the way.
  lockedCell,

  /// The die is a given and cannot move.
  lockedDie,

  /// The die came from a hint and stays where it is.
  hintDie,

  /// There is no die to pick up.
  emptyCell,

  /// The move target is the cell the die is on.
  sameCell,

  /// The tray has no die of that face left.
  noDiceLeft,

  /// The move budget is spent.
  outOfMoves,

  /// The level is won or lost.
  gameOver,

  /// The undo history is empty.
  nothingToUndo,

  /// There is no decoy on the board or in the tray.
  noDecoys,

  /// Every clue is already visible.
  nothingHidden,

  /// No hidden clue has that id.
  unknownClue,

  /// No cell can be helped right now.
  noHintAvailable,

  /// Extra moves only apply to a lost level with a move limit.
  cannotAddMoves,
}

extension RejectReasonText on RejectReason {
  /// A short player-facing line, or null when the refusal is obvious.
  String? get message => switch (this) {
    RejectReason.outOfBounds => null,
    RejectReason.hole => null,
    RejectReason.occupied => null,
    RejectReason.lockedCell => 'That die is locked',
    RejectReason.lockedDie => 'That die is locked',
    RejectReason.hintDie => 'A hint die stays where it is',
    RejectReason.emptyCell => null,
    RejectReason.sameCell => null,
    RejectReason.noDiceLeft => 'No dice of that value left',
    RejectReason.outOfMoves => 'No moves left',
    RejectReason.gameOver => null,
    RejectReason.nothingToUndo => 'Nothing to undo',
    RejectReason.noDecoys => 'No decoys to clear',
    RejectReason.nothingHidden => 'All clues are visible',
    RejectReason.unknownClue => null,
    RejectReason.noHintAvailable => 'No hint is possible right now',
    RejectReason.cannotAddMoves => null,
  };
}

/// What an engine action did.
sealed class ActionResult extends Equatable {
  const ActionResult();

  @override
  List<Object?> get props => const [];
}

final class Placed extends ActionResult {
  const Placed(this.position, this.value, {this.isDecoy = false});

  final Position position;
  final DieValue value;
  final bool isDecoy;

  @override
  List<Object?> get props => [position, value, isDecoy];
}

final class Moved extends ActionResult {
  const Moved(this.from, this.to, this.value);

  final Position from;
  final Position to;
  final DieValue value;

  @override
  List<Object?> get props => [from, to, value];
}

/// A die replaced the die that sat on [position]. The old die went back to the
/// tray; [from] is the cell the new die came from, null for a tray die.
final class Replaced extends ActionResult {
  const Replaced(
    this.position,
    this.value,
    this.oldValue, {
    this.from,
  });

  final Position position;
  final DieValue value;
  final DieValue oldValue;
  final Position? from;

  @override
  List<Object?> get props => [position, value, oldValue, from];
}

final class Removed extends ActionResult {
  const Removed(this.position, this.value, {this.isDecoy = false});

  final Position position;
  final DieValue value;
  final bool isDecoy;

  @override
  List<Object?> get props => [position, value, isDecoy];
}

final class Rejected extends ActionResult {
  const Rejected(this.reason);

  final RejectReason reason;

  @override
  List<Object?> get props => [reason];
}

final class Undone extends ActionResult {
  const Undone({required this.movesRestored});

  final int movesRestored;

  @override
  List<Object?> get props => [movesRestored];
}

/// A hint die landed on [position]. [returned] is the player die the hint sent
/// back to the tray first, when the cell held one.
final class Hinted extends ActionResult {
  const Hinted(this.position, this.value, {this.returned});

  final Position position;
  final DieValue value;
  final Position? returned;

  @override
  List<Object?> get props => [position, value, returned];
}

final class Revealed extends ActionResult {
  const Revealed(this.clueIds);

  final List<String> clueIds;

  @override
  List<Object?> get props => [clueIds];
}

/// Extra moves granted after a loss. The status is back to playing.
final class MovesAdded extends ActionResult {
  const MovesAdded(this.count);

  final int count;

  @override
  List<Object?> get props => [count];
}

final class DecoysCleared extends ActionResult {
  const DecoysCleared(this.count, {this.usedFreeAllowance = false});

  /// Dice removed from the board and the tray together.
  final int count;

  /// True when this use spent the level's free Clear Decoys allowance, so the
  /// controller must not take one from the inventory.
  final bool usedFreeAllowance;

  @override
  List<Object?> get props => [count, usedFreeAllowance];
}
