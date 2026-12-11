import 'package:equatable/equatable.dart';

import 'position.dart';

/// One grid slot. A hole holds no cell, so no die can go there.
class Cell extends Equatable {
  const Cell({required this.position, this.isHole = false});

  final Position position;
  final bool isHole;

  bool get isPlayable => !isHole;

  Map<String, Object?> toJson() => {
    'position': position.toJson(),
    'isHole': isHole,
  };

  factory Cell.fromJson(Map<String, Object?> json) => Cell(
    position: Position.fromJson(json['position']! as Map<String, Object?>),
    isHole: json['isHole'] as bool? ?? false,
  );

  @override
  List<Object?> get props => [position, isHole];

  @override
  String toString() => '${isHole ? 'hole' : 'cell'}${position.toJson()}';
}
