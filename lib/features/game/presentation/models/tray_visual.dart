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

  /// How many dice of this face are left, or null when the stack is unlimited.
  /// An unlimited slot never fades and shows no count badge.
  final int? count;

  /// A decoy stack: same face, drawn with the decoy marker.
  final bool isDecoy;

  bool get isUnlimited => count == null;

  bool get isUsedUp => count != null && count! <= 0;

  /// The die this slot draws. A decoy stack draws as a normal die: only the
  /// sums tell the player it is a decoy.
  DieVisual get die => DieVisual(
    value: value,
    kind: isUsedUp ? DieKind.ghost : DieKind.normal,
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
