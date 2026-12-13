import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// One line colour of the board: rows and columns each take a tone from a
/// fixed family, so a row colour never looks like a column colour.
///
/// [strong] fills a clue tile and the bar on a cell's top edge, [soft] tints
/// the cells of that line, and [onStrong] is the text colour that stays
/// readable on [strong] (AA for large bold numbers).
@immutable
class LineColorTone {
  const LineColorTone({
    required this.strong,
    required this.soft,
    required this.onStrong,
  });

  final Color strong;
  final Color soft;
  final Color onStrong;

  @override
  bool operator ==(Object other) => other is LineColorTone && other.strong == strong;

  @override
  int get hashCode => strong.hashCode;
}

/// Six flat hues with no red and no green: blue, amber, purple for rows;
/// teal, pink, orange for columns.
///
/// Each family alternates dark and light tones, so neighbouring clues differ
/// in lightness even when the hue is hard to tell apart.
abstract final class LineColorPalette {
  static const LineColorTone blue = LineColorTone(
    strong: Color(0xFF2A62C8),
    soft: Color(0xFFDCE7FA),
    onStrong: Color(0xFFFFFFFF),
  );

  static const LineColorTone amber = LineColorTone(
    strong: Color(0xFFE8B023),
    soft: Color(0xFFFBF0D0),
    onStrong: Color(0xFF1B1F3B),
  );

  static const LineColorTone purple = LineColorTone(
    strong: Color(0xFF6F3FA8),
    soft: Color(0xFFEADFF7),
    onStrong: Color(0xFFFFFFFF),
  );

  static const LineColorTone teal = LineColorTone(
    strong: Color(0xFF0E7B86),
    soft: Color(0xFFD6EFF0),
    onStrong: Color(0xFFFFFFFF),
  );

  static const LineColorTone pink = LineColorTone(
    strong: Color(0xFFF0A0BE),
    soft: Color(0xFFFBE2EC),
    onStrong: Color(0xFF1B1F3B),
  );

  static const LineColorTone orange = LineColorTone(
    strong: Color(0xFFB35410),
    soft: Color(0xFFFBE6D6),
    onStrong: Color(0xFFFFFFFF),
  );

  /// Row family, in the order a row clue takes them: dark, light, mid.
  static const List<LineColorTone> rows = [blue, amber, purple];

  /// Column family, same idea: dark, light, mid.
  static const List<LineColorTone> columns = [teal, pink, orange];
}
