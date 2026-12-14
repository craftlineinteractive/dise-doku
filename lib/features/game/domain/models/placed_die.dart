import 'package:equatable/equatable.dart';

import 'die_value.dart';

/// A die that sits on the board.
///
/// [isLocked] marks a given the player cannot move. [isHint] marks a die the
/// hint booster placed: it is fixed too, and it can never be replaced.
/// [isDecoy] marks a die that is a decoy; a decoy looks like any die and still
/// counts in a line sum, but a level is only won when every clue matches, and
/// "clear decoys" removes them.
class PlacedDie extends Equatable {
  const PlacedDie({
    required this.value,
    this.isLocked = false,
    this.isHint = false,
    this.isDecoy = false,
  });

  final DieValue value;
  final bool isLocked;
  final bool isHint;
  final bool isDecoy;

  /// A die the player may not pick up, move or replace.
  bool get isFixed => isLocked || isHint;

  PlacedDie copyWith({
    DieValue? value,
    bool? isLocked,
    bool? isHint,
    bool? isDecoy,
  }) => PlacedDie(
    value: value ?? this.value,
    isLocked: isLocked ?? this.isLocked,
    isHint: isHint ?? this.isHint,
    isDecoy: isDecoy ?? this.isDecoy,
  );

  Map<String, Object?> toJson() => {
    'value': value.toJson(),
    'isLocked': isLocked,
    'isHint': isHint,
    'isDecoy': isDecoy,
  };

  factory PlacedDie.fromJson(Map<String, Object?> json) => PlacedDie(
    value: DieValue.fromJson(json['value']),
    isLocked: json['isLocked'] as bool? ?? false,
    isHint: json['isHint'] as bool? ?? false,
    isDecoy: json['isDecoy'] as bool? ?? false,
  );

  @override
  List<Object?> get props => [value, isLocked, isHint, isDecoy];

  @override
  String toString() =>
      'die(${value.value}${isLocked ? ', locked' : ''}'
      '${isHint ? ', hint' : ''}${isDecoy ? ', decoy' : ''})';
}
