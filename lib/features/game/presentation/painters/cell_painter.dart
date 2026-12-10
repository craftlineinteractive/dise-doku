import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../../core/theme/app_game_colors.dart';
import '../models/clue_visual.dart';
import '../models/die_visual.dart';
import 'board_metrics.dart';

/// What a board cell should look like right now.
enum CellVisualState { empty, highlighted, invalidHighlight, hint, occupied }

/// Paints the inset grey cell: gradient fill, inner shadow, bottom highlight
/// and an optional glow ring for hover, invalid drop or hint.
class CellPainter extends CustomPainter {
  CellPainter({required this.state, this.pulse = 0});

  final CellVisualState state;

  /// 0..1 hint pulse, driven by the cell widget.
  final double pulse;

  final Paint _fill = Paint()..isAntiAlias = true;
  final Paint _stroke = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Rect.fromLTWH(
      (size.width - s) / 2,
      (size.height - s) / 2,
      s,
      s,
    );
    final radius = Radius.circular(BoardMetrics.cellRadius(s));
    final rrect = RRect.fromRectAndRadius(rect, radius);

    // Face.
    _fill.shader = GameGradients.cell.createShader(rect);
    canvas.drawRRect(rrect, _fill);
    _fill.shader = null;

    // Inner shadow: a dark stroke along the top-left edge.
    _stroke
      ..strokeWidth = s * BoardMetrics.cellInnerShadowRatio
      ..shader = GameGradients.cellInner.createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(s * BoardMetrics.cellInnerShadowRatio / 2),
        radius,
      ),
      _stroke,
    );
    _stroke.shader = null;

    // Bottom highlight: white stroke clipped to the lower part of the cell.
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(rect.left, rect.top + s * 0.55, rect.right, rect.bottom),
    );
    _stroke
      ..strokeWidth = s * 0.05
      ..color = GameColors.cellBottomLight;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(s * 0.025), radius),
      _stroke,
    );
    canvas.restore();

    if (state == CellVisualState.highlighted) {
      _paintRing(canvas, rect, radius, s, GameColors.highlightGreen, 0.95);
    } else if (state == CellVisualState.invalidHighlight) {
      _paintRing(canvas, rect, radius, s, GameColors.highlightRed, 0.9);
    } else if (state == CellVisualState.hint) {
      final glow = 0.45 + 0.45 * pulse;
      _paintRing(canvas, rect, radius, s, GameColors.hintGold, glow);
      _fill
        ..shader = null
        ..color = GameColors.hintGold.withValues(alpha: 0.16 * pulse);
      canvas.drawRRect(rrect, _fill);
    }
  }

  void _paintRing(
    Canvas canvas,
    Rect rect,
    Radius radius,
    double s,
    Color color,
    double alpha,
  ) {
    final spread = s * BoardMetrics.cellGlowSpreadRatio;
    _stroke
      ..shader = null
      ..strokeWidth = s * BoardMetrics.cellGlowWidthRatio;

    _fill
      ..shader = null
      ..color = color.withValues(alpha: 0.22 * alpha);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(spread), radius),
      _fill,
    );

    _stroke.color = color.withValues(alpha: alpha);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(s * 0.04), radius),
      _stroke,
    );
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
