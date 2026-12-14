import 'package:equatable/equatable.dart';

/// UI view model, will be mapped from the domain model later.
enum DieKind {
  /// A normal die the player placed.
  normal,

  /// Placed and locked: cannot be removed.
  locked,

  /// A decoy stack. It draws exactly like a normal die, so this kind is only
  /// kept for the older screens and tests that name it.
  decoy,

  /// A die the hint booster placed: fixed, with a bulb badge.
  hint,

  /// Used-up tray slot: drawn as a faded outline.
  ghost,
}

/// UI view model, will be mapped from the domain model later.
class DieVisual extends Equatable {
  const DieVisual({required this.value, this.kind = DieKind.normal})
    : assert(value >= 1 && value <= 6, 'Die value must be 1..6');

  final int value;

  final DieKind kind;

  bool get isLocked => kind == DieKind.locked;

  bool get isDecoy => kind == DieKind.decoy;

  bool get isGhost => kind == DieKind.ghost;

  bool get isHint => kind == DieKind.hint;

  DieVisual copyWith({int? value, DieKind? kind}) =>
      DieVisual(value: value ?? this.value, kind: kind ?? this.kind);

  @override
  List<Object?> get props => [value, kind];
}
