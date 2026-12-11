import 'package:equatable/equatable.dart';

import 'clue.dart';

/// How a clue reads right now.
enum ClueProgress {
  /// No die on the line yet.
  pending,

  /// The constraint is satisfied.
  matched,

  /// Dice are on the line, but the constraint is not satisfied.
  mismatch,
}

/// One clue and the current state of its line.
class ClueStatus extends Equatable {
  const ClueStatus({
    required this.clue,
    required this.current,
    required this.progress,
    this.isRevealed = false,
  });

  final Clue clue;

  /// Sum of the dice that count in the line (decoys included by default).
  final int current;

  final ClueProgress progress;

  /// A hidden clue that a reveal booster has flipped.
  final bool isRevealed;

  /// The target the tile shows, when the constraint has one.
  int? get target => clue.target;

  bool get isSatisfied => progress == ClueProgress.matched;

  /// Hidden and not yet revealed: the tile shows "?".
  bool get isHidden => clue.isHidden && !isRevealed;

  @override
  List<Object?> get props => [clue, current, progress, isRevealed];

  @override
  String toString() => 'clue(${clue.id}, $current, ${progress.name})';
}
