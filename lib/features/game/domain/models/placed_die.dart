import 'package:equatable/equatable.dart';

import 'die_value.dart';

/// A die that sits on the board.
///
/// [isLocked] marks a given the player cannot move. [isDecoy] marks a die that
/// is a decoy; a decoy still counts in a line sum, but a level is only won when
/// every clue matches, and "clear decoys" removes them.
class PlacedDie extends Equatable {
  const PlacedDie({
    required this.value,
    this.isLocked = false,
    this.isDecoy = false,
  });

  final DieValue value;
  final bool isLocked;
  final bool isDecoy;

  PlacedDie copyWith({DieValue? value, bool? isLocked, bool? isDecoy}) =>
      PlacedDie(
        value: value ?? this.value,
        isLocked: isLocked ?? this.isLocked,
        isDecoy: isDecoy ?? this.isDecoy,
      );

  Map<String, Object?> toJson() => {
    'value': value.toJson(),
    'isLocked': isLocked,
    'isDecoy': isDecoy,
  };

  factory PlacedDie.fromJson(Map<String, Object?> json) => PlacedDie(
    value: DieValue.fromJson(json['value']),
    isLocked: json['isLocked'] as bool? ?? false,
    isDecoy: json['isDecoy'] as bool? ?? false,
  );

  @override
  List<Object?> get props => [value, isLocked, isDecoy];

  @override
  String toString() =>
      'die(${value.value}${isLocked ? ', locked' : ''}'
      '${isDecoy ? ', decoy' : ''})';
}
