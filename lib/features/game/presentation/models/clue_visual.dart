import 'package:equatable/equatable.dart';

/// UI view model, will be mapped from the domain model later.
enum ClueSide { top, bottom, left, right }

/// UI view model, will be mapped from the domain model later.
enum ClueState {
  /// Untouched line: the player can still reach the target.
  pending,

  /// Current sum equals the target.
  matched,

  /// Current sum went past the target.
  mismatch,

  /// Clue is covered until a booster reveals it.
  hidden,
}

/// UI view model, will be mapped from the domain model later.
class ClueVisual extends Equatable {
  const ClueVisual({
    required this.side,
    required this.lineIndex,
    required this.target,
    this.current = 0,
    this.state = ClueState.pending,
  });

  final ClueSide side;

  /// Row index for left/right clues, column index for top/bottom clues.
  final int lineIndex;

  final int target;
  final int current;
  final ClueState state;

  /// The small number is only drawn once the line holds at least one die.
  bool get showsCurrent => current > 0 && state != ClueState.hidden;

  ClueVisual copyWith({int? target, int? current, ClueState? state}) =>
      ClueVisual(
        side: side,
        lineIndex: lineIndex,
        target: target ?? this.target,
        current: current ?? this.current,
        state: state ?? this.state,
      );

  @override
  List<Object?> get props => [side, lineIndex, target, current, state];
}
