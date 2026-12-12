import 'package:equatable/equatable.dart';

import 'die_value.dart';

/// One palette slot: a face the player may place, and how many are left.
///
/// [count] is null for an unlimited stack. An unlimited stack never runs out:
/// placing a die does not decrement it and returning one does not increment it.
/// A limited stack always holds at least one die more than the solution needs.
///
/// A decoy stack is a separate stack with the same face, flagged as decoy.
class TrayStack extends Equatable {
  const TrayStack({
    required this.value,
    required this.count,
    this.isDecoy = false,
  });

  /// An unlimited stack: the value is reusable any number of times.
  const TrayStack.unlimited({required this.value, this.isDecoy = false})
    : count = null;

  final DieValue value;

  /// Dice left, or null when the stack is unlimited.
  final int? count;

  final bool isDecoy;

  /// True when the player can place this value any number of times.
  bool get isUnlimited => count == null;

  /// True when at least one die of this face is left.
  bool get hasLeft => count == null || count! > 0;

  bool get isEmpty => !hasLeft;

  /// A limited stack with a new count. An unlimited stack stays unlimited.
  TrayStack withCount(int count) => isUnlimited
      ? this
      : TrayStack(value: value, count: count, isDecoy: isDecoy);

  Map<String, Object?> toJson() => {
    'v': value.toJson(),
    if (count != null) 'n': count,
    if (isDecoy) 'decoy': true,
  };

  factory TrayStack.fromJson(Map<String, Object?> json) => TrayStack(
    value: DieValue.fromJson(json['v'] ?? json['value']),
    count: (json['n'] ?? json['count']) as int?,
    isDecoy: (json['decoy'] ?? json['isDecoy']) as bool? ?? false,
  );

  @override
  List<Object?> get props => [value, count, isDecoy];

  @override
  String toString() =>
      '${value.value}x${count ?? 'any'}${isDecoy ? ' decoy' : ''}';
}
