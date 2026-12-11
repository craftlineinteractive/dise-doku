import 'package:equatable/equatable.dart';

import 'die_value.dart';

/// How many dice of one face the player still holds.
///
/// A decoy stack is a separate stack with the same face, flagged as decoy.
class TrayStack extends Equatable {
  const TrayStack({
    required this.value,
    required this.count,
    this.isDecoy = false,
  });

  final DieValue value;
  final int count;
  final bool isDecoy;

  bool get isEmpty => count <= 0;

  TrayStack withCount(int count) =>
      TrayStack(value: value, count: count, isDecoy: isDecoy);

  Map<String, Object?> toJson() => {
    'value': value.toJson(),
    'count': count,
    'isDecoy': isDecoy,
  };

  factory TrayStack.fromJson(Map<String, Object?> json) => TrayStack(
    value: DieValue.fromJson(json['value']),
    count: json['count']! as int,
    isDecoy: json['isDecoy'] as bool? ?? false,
  );

  @override
  List<Object?> get props => [value, count, isDecoy];

  @override
  String toString() =>
      '${value.value}x$count${isDecoy ? ' decoy' : ''}';
}
