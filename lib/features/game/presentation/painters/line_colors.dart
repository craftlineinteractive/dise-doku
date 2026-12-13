import '../../../../core/theme/line_color_palette.dart';
import '../models/clue_visual.dart';

/// Picks the colour of every board line from the palette.
///
/// Rows take the row family and columns take the column family, so a row
/// never shares a colour with a column. Inside a family the tones alternate
/// dark, light, mid, so two neighbouring clues never share a colour either.
abstract final class LineColors {
  /// Colour of the row with [lineIndex] (its left or right clue).
  static LineColorTone row(int lineIndex) =>
      LineColorPalette.rows[lineIndex % LineColorPalette.rows.length];

  /// Colour of the column with [lineIndex] (its top or bottom clue).
  static LineColorTone column(int lineIndex) =>
      LineColorPalette.columns[lineIndex % LineColorPalette.columns.length];

  /// Colour of the line a clue on [side] at [lineIndex] describes.
  static LineColorTone forClue(ClueSide side, int lineIndex) => switch (side) {
    ClueSide.left || ClueSide.right => row(lineIndex),
    ClueSide.top || ClueSide.bottom => column(lineIndex),
  };
}
