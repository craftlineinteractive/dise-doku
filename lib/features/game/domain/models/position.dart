import 'package:equatable/equatable.dart';

/// A grid coordinate. Row 0 is the top row, column 0 is the left column.
class Position extends Equatable implements Comparable<Position> {
  const Position(this.row, this.col);

  final int row;
  final int col;

  bool isInside(int rows, int cols) =>
      row >= 0 && row < rows && col >= 0 && col < cols;

  Map<String, Object?> toJson() => {'row': row, 'col': col};

  factory Position.fromJson(Map<String, Object?> json) {
    final row = json['row'];
    final col = json['col'];
    if (row is! int || col is! int) {
      throw FormatException('Position needs int row and col, got $json');
    }
    return Position(row, col);
  }

  @override
  int compareTo(Position other) =>
      row != other.row ? row.compareTo(other.row) : col.compareTo(other.col);

  @override
  List<Object?> get props => [row, col];

  @override
  String toString() => '($row, $col)';
}
