import 'package:equatable/equatable.dart';

import 'die_value.dart';

/// Which edge of the board a clue sits on.
enum ClueSide { top, bottom, left, right }

extension ClueSideAxis on ClueSide {
  /// Left and right clues belong to a row; top and bottom clues to a column.
  bool get isRow => this == ClueSide.left || this == ClueSide.right;

  bool get isColumn => !isRow;
}

/// A rule for the dice in one line.
///
/// Only [SumConstraint] exists today. Colour rules and other ideas add new
/// subclasses; nothing else in the engine may assume a sum.
abstract class LineConstraint {
  const LineConstraint();

  /// The values of every die that counts in the line, in line order. Empty
  /// cells are left out.
  bool isSatisfied(List<int> lineValues);

  /// The number a clue tile shows, when the rule has one.
  int? get displayTarget;

  /// Stable name used by JSON.
  String get typeName;

  Map<String, Object?> toJson();

  static LineConstraint fromJson(Map<String, Object?> json) {
    final type = json['type'];
    if (type == SumConstraint.sumType) {
      final target = json['target'];
      if (target is! int) {
        throw FormatException('SumConstraint needs an int target, got $target');
      }
      return SumConstraint(target);
    }
    throw FormatException('Unknown constraint type "$type"');
  }
}

/// The dice in the line add up to [target].
class SumConstraint extends LineConstraint {
  const SumConstraint(this.target);

  /// Stable name used by JSON.
  static const String sumType = 'sum';

  final int target;

  @override
  bool isSatisfied(List<int> lineValues) {
    var sum = 0;
    for (final value in lineValues) {
      sum += value;
    }
    return sum == target;
  }

  @override
  int? get displayTarget => target;

  @override
  String get typeName => SumConstraint.sumType;

  @override
  Map<String, Object?> toJson() => {'type': typeName, 'target': target};

  @override
  bool operator ==(Object other) =>
      other is SumConstraint && other.target == target;

  @override
  int get hashCode => Object.hash(SumConstraint, target);

  @override
  String toString() => 'sum($target)';
}

/// A clue on one line of the board. [isHidden] clues show "?" until a reveal
/// booster flips them; the sum still counts against the real target.
class Clue extends Equatable {
  const Clue({
    required this.id,
    required this.side,
    required this.lineIndex,
    required this.constraint,
    this.isHidden = false,
  });

  final String id;
  final ClueSide side;

  /// Row index for left/right clues, column index for top/bottom clues.
  final int lineIndex;

  final LineConstraint constraint;
  final bool isHidden;

  int? get target => constraint.displayTarget;

  Clue copyWith({LineConstraint? constraint, bool? isHidden}) => Clue(
    id: id,
    side: side,
    lineIndex: lineIndex,
    constraint: constraint ?? this.constraint,
    isHidden: isHidden ?? this.isHidden,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'side': side.name,
    'lineIndex': lineIndex,
    'constraint': constraint.toJson(),
    'isHidden': isHidden,
  };

  factory Clue.fromJson(Map<String, Object?> json) {
    final sideName = json['side'];
    ClueSide? side;
    for (final candidate in ClueSide.values) {
      if (candidate.name == sideName) side = candidate;
    }
    if (side == null) {
      throw FormatException('Unknown clue side "$sideName"');
    }
    return Clue(
      id: json['id']! as String,
      side: side,
      lineIndex: json['lineIndex']! as int,
      constraint: LineConstraint.fromJson(
        json['constraint']! as Map<String, Object?>,
      ),
      isHidden: json['isHidden'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, side, lineIndex, constraint, isHidden];

  @override
  String toString() => 'clue($id, ${side.name} $lineIndex, $constraint)';
}

/// True when every value is a legal die face.
bool areValidDieValues(List<int> values) =>
    values.every((v) => v >= DieValue.min && v <= DieValue.max);
