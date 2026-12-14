import 'package:equatable/equatable.dart';

/// Every rule the engine can switch. The defaults are the rules the game ships
/// with; see `docs/game_rules.md`.
class RuleSet extends Equatable {
  const RuleSet({
    this.placementCostsMove = true,
    this.moveCostsMove = true,
    this.removalCostsMove = true,
    this.replaceCostsMoves = true,
    this.undoRefundsMove = true,
    this.lockedDiceCanMove = false,
    this.decoysCountInSums = true,
    this.loseWhenMovesRunOut = true,
    this.revealAllHidden = false,
    this.undoLimit = 200,
    this.underTargetShowsMismatch = true,
  });

  /// Placing a die from the tray costs one move.
  final bool placementCostsMove;

  /// Moving a placed die to another empty cell costs one move.
  final bool moveCostsMove;

  /// Returning a placed die to the tray costs one move.
  final bool removalCostsMove;

  /// Dropping a die on an occupied cell (the old die returns to the tray)
  /// costs one move.
  final bool replaceCostsMoves;

  /// Undo restores the move count of the snapshot it returns to.
  final bool undoRefundsMove;

  /// Locked givens can be moved. Off: they cannot.
  final bool lockedDiceCanMove;

  /// Decoy dice count in a line sum. On: they count like any die.
  final bool decoysCountInSums;

  /// No moves left means lost. Off: the player can keep tapping.
  final bool loseWhenMovesRunOut;

  /// Reveal turns every hidden clue at once. Off: one clue per use.
  final bool revealAllHidden;

  /// How many snapshots the undo history keeps.
  final int undoLimit;

  /// A line below its target reads as mismatch. Off: only a line that went
  /// over its target turns red, and an under-target line stays neutral.
  final bool underTargetShowsMismatch;

  /// The rules the shipped game uses.
  static const RuleSet standard = RuleSet();

  RuleSet copyWith({
    bool? placementCostsMove,
    bool? moveCostsMove,
    bool? removalCostsMove,
    bool? replaceCostsMoves,
    bool? undoRefundsMove,
    bool? lockedDiceCanMove,
    bool? decoysCountInSums,
    bool? loseWhenMovesRunOut,
    bool? revealAllHidden,
    int? undoLimit,
    bool? underTargetShowsMismatch,
  }) => RuleSet(
    placementCostsMove: placementCostsMove ?? this.placementCostsMove,
    moveCostsMove: moveCostsMove ?? this.moveCostsMove,
    removalCostsMove: removalCostsMove ?? this.removalCostsMove,
    replaceCostsMoves: replaceCostsMoves ?? this.replaceCostsMoves,
    undoRefundsMove: undoRefundsMove ?? this.undoRefundsMove,
    lockedDiceCanMove: lockedDiceCanMove ?? this.lockedDiceCanMove,
    decoysCountInSums: decoysCountInSums ?? this.decoysCountInSums,
    loseWhenMovesRunOut: loseWhenMovesRunOut ?? this.loseWhenMovesRunOut,
    revealAllHidden: revealAllHidden ?? this.revealAllHidden,
    undoLimit: undoLimit ?? this.undoLimit,
    underTargetShowsMismatch:
        underTargetShowsMismatch ?? this.underTargetShowsMismatch,
  );

  @override
  List<Object?> get props => [
    placementCostsMove,
    moveCostsMove,
    removalCostsMove,
    replaceCostsMoves,
    undoRefundsMove,
    lockedDiceCanMove,
    decoysCountInSums,
    loseWhenMovesRunOut,
    revealAllHidden,
    undoLimit,
    underTargetShowsMismatch,
  ];
}
