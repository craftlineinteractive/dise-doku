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
/// State is shown with fill colour only: a green tint for a valid drop, a red
/// tint for an invalid one, a pulsing gold tint for a hint.
class CellPainter extends CustomPainter {
  CellPainter({required this.state, this.pulse = 0});

  final CellVisualState state;

  /// 0..1 hint pulse, driven by the cell widget.
  final double pulse;

  final Paint _fill = Paint()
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
  }

  Color _colorFor() {
    const base = GameColors.cellFlat;
    const t = BoardMetrics.cellTintRatio;
    return switch (state) {
      CellVisualState.empty || CellVisualState.occupied => base,
      CellVisualState.highlighted =>
        Color.lerp(base, GameColors.cellHighlightGreen, t * 1.4)!,
      CellVisualState.invalidHighlight =>
        Color.lerp(base, GameColors.cellHighlightRed, t)!,
      CellVisualState.hint => Color.lerp(
        base,
        GameColors.cellHintGold,
        0.25 + 0.35 * pulse,
      )!,
    };
  }

  @override
  bool shouldRepaint(CellPainter old) =>
      old.state != state || old.pulse != pulse;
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
