import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../../core/theme/app_game_colors.dart';
import '../models/clue_visual.dart';
import '../models/die_visual.dart';
import 'board_metrics.dart';

/// What a board cell should look like right now.
enum CellVisualState { empty, highlighted, invalidHighlight, hint, occupied }

/// Paints a cell as one flat rounded fill: no border, no rim, no shadow.
///
/// The fill is the soft tint of the cell's row, and a small bar on the top
/// edge carries the colour of the cell's column, so every cell points at the
/// two clues that watch it. A cell on a line with no clue keeps the neutral
/// grey fill and no bar.
///
/// State is shown with fill colour only: a green tint for a valid drop, a red
/// tint for an invalid one, a pulsing gold tint for a hint.
class CellPainter extends CustomPainter {
  CellPainter({required this.state, this.pulse = 0, this.fill, this.bar});

  final CellVisualState state;

  /// 0..1 hint pulse, driven by the cell widget.
  final double pulse;

  /// Soft tint of the row that watches this cell, or null for neutral grey.
  final Color? fill;

  /// Colour of the column that watches this cell, shown on the top edge.
  final Color? bar;

  final Paint _fill = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.fill;

  final Paint _barPaint = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Rect.fromLTWH(
      (size.width - s) / 2,
      (size.height - s) / 2,
      s,
      s,
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(BoardMetrics.cellRadius(s)),
    );

    _fill.color = _colorFor();
    canvas.drawRRect(rrect, _fill);

    final barColor = bar;
    if (barColor != null) {
      final barWidth = s * BoardMetrics.cellBarWidthRatio;
      final barHeight = s * BoardMetrics.cellBarHeightRatio;
      final barRect = Rect.fromLTWH(
        rect.left + (s - barWidth) / 2,
        rect.top + s * BoardMetrics.cellBarTopRatio,
        barWidth,
        barHeight,
      );
      _barPaint.color = barColor;
      canvas.drawRRect(
        RRect.fromRectAndRadius(barRect, Radius.circular(barHeight / 2)),
        _barPaint,
      );
    }
  }

  Color _colorFor() {
    final base = fill ?? GameColors.cellFlat;
    final t = BoardMetrics.cellTintRatio;
    return switch (state) {
      CellVisualState.empty || CellVisualState.occupied => base,
      CellVisualState.highlighted =>
        Color.lerp(base, GameColors.cellHighlightGreen, t * 1.4)!,
      CellVisualState.invalidHighlight =>
        Color.lerp(base, GameColors.cellHighlightRed, t)!,
      CellVisualState.hint =>
        Color.lerp(base, GameColors.cellHintGold, 0.25 + 0.35 * pulse)!,
    };
  }

  @override
  bool shouldRepaint(CellPainter old) =>
      old.state != state ||
      old.pulse != pulse ||
      old.fill != fill ||
      old.bar != bar;
}

/// Chooses the cell look from its view model flags.
CellVisualState cellStateFor({
  required bool isHole,
  required DieVisual? die,
  required bool isHighlighted,
  required bool isHint,
  required bool invalidHighlight,
}) {
  if (isHole) return CellVisualState.empty;
  if (isHint) return CellVisualState.hint;
  if (invalidHighlight) return CellVisualState.invalidHighlight;
  if (isHighlighted) return CellVisualState.highlighted;
  if (die != null) return CellVisualState.occupied;
  return CellVisualState.empty;
}

/// Eased pulse shared by the cell hint and the hidden clue shimmer.
double pulseWave(double t) => 0.5 + 0.5 * math.sin(t * math.pi * 2);

/// Clue side as the words used by semantics labels.
String clueSideLabel(ClueSide side) => switch (side) {
  ClueSide.top || ClueSide.bottom => 'Column',
  ClueSide.left || ClueSide.right => 'Row',
};
