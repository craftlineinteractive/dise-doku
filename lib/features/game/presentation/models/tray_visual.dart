import 'package:equatable/equatable.dart';

import 'die_visual.dart';

/// UI view model, will be mapped from the domain model later.
class TraySlotVisual extends Equatable {
  const TraySlotVisual({
    required this.value,
    required this.count,
    this.isDecoy = false,
  }) : assert(value >= 1 && value <= 6, 'Die value must be 1..6');

  final int value;

  /// How many dice of this face are left. 0 draws the faded ghost die.
  final int count;

  /// A decoy stack: same face, drawn with the decoy marker.
  final bool isDecoy;

  bool get isUsedUp => count <= 0;

  DieVisual get die => DieVisual(
    value: value,
    kind: isUsedUp
        ? DieKind.ghost
        : isDecoy
        ? DieKind.decoy
        : DieKind.normal,
  );

  TraySlotVisual copyWith({int? count, bool? isDecoy}) => TraySlotVisual(
    value: value,
    count: count ?? this.count,
    isDecoy: isDecoy ?? this.isDecoy,
  );

  @override
  List<Object?> get props => [value, count, isDecoy];
}

/// UI view model, will be mapped from the domain model later.
class TrayVisual extends Equatable {
  const TrayVisual({required this.slots});

  final List<TraySlotVisual> slots;

  bool get isEmpty => slots.every((slot) => slot.isUsedUp);

  TrayVisual copyWith({List<TraySlotVisual>? slots}) =>
      TrayVisual(slots: slots ?? this.slots);

  @override
  List<Object?> get props => [slots];
}
