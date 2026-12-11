import 'package:equatable/equatable.dart';

/// A die face. The constructor throws unless the value is 1 to 6, so an
/// invalid value cannot enter the domain.
class DieValue extends Equatable implements Comparable<DieValue> {
  const DieValue._(this.value);

  factory DieValue(int value) {
    if (value < min || value > max) {
      throw ArgumentError.value(value, 'value', 'A die shows $min to $max pips');
    }
    return DieValue._(value);
  }

  static const int min = 1;
  static const int max = 6;

  static const DieValue one = DieValue._(1);
  static const DieValue two = DieValue._(2);
  static const DieValue three = DieValue._(3);
  static const DieValue four = DieValue._(4);
  static const DieValue five = DieValue._(5);
  static const DieValue six = DieValue._(6);

  static const List<DieValue> all = [one, two, three, four, five, six];

  final int value;

  int toJson() => value;

  factory DieValue.fromJson(Object? json) {
    if (json is! int) {
      throw FormatException('DieValue json must be an int, got $json');
    }
    return DieValue(json);
  }

  @override
  int compareTo(DieValue other) => value.compareTo(other.value);

  @override
  List<Object?> get props => [value];

  @override
  String toString() => '$value';
}
