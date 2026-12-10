import 'package:flutter/rendering.dart';

import '../../../../core/theme/app_game_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../models/die_visual.dart';
import 'board_metrics.dart';

/// Pip positions for a face, in unit coordinates (0..1) of the die face.
///
/// Seven-segment style 3x3 grid: values 2, 3 and 6 read as diagonals and
/// columns, so every face is unambiguous at small sizes.
abstract final class DiePips {
  static const List<Offset> _center = [Offset(0.5, 0.5)];
  static const List<Offset> _two = [Offset(0.29, 0.29), Offset(0.71, 0.71)];
  static const List<Offset> _three = [
    Offset(0.29, 0.29),
    Offset(0.5, 0.5),
    Offset(0.71, 0.71),
  ];
  static const List<Offset> _four = [
    Offset(0.29, 0.29),
    Offset(0.71, 0.29),
    Offset(0.29, 0.71),
    Offset(0.71, 0.71),
  ];
  static const List<Offset> _five = [
    Offset(0.29, 0.29),
    Offset(0.71, 0.29),
    Offset(0.5, 0.5),
    Offset(0.29, 0.71),
    Offset(0.71, 0.71),
  ];
  static const List<Offset> _six = [
    Offset(0.29, 0.29),
    Offset(0.29, 0.5),
    Offset(0.29, 0.71),
    Offset(0.71, 0.29),
    Offset(0.71, 0.5),
    Offset(0.71, 0.71),
  ];

  /// Unit positions for [value] (1..6).
  static List<Offset> positions(int value) => switch (value) {
    1 => _center,
    2 => _two,
    3 => _three,
    4 => _four,
    5 => _five,
    6 => _six,
    _ => _center,
  };
}

/// Paints one die: cream face, darker lip, gloss strip and shaded pips.
///
/// The painter keeps its [Paint] objects as fields and only compares value,
/// kind and drag state in [shouldRepaint], so a static die costs one repaint.
class DiePainter extends CustomPainter {
  DiePainter({required this.value, required this.kind, this.dragging = false});

  final int value;
  final DieKind kind;
  final bool dragging;

  final Paint _fill = Paint()..isAntiAlias = true;
  final Paint _stroke = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke;
  final Paint _gloss = Paint()..isAntiAlias = true;
  final Paint _pipPaint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final left = (size.width - s) / 2;
    final top = (size.height - s) / 2;
    final lip = s * BoardMetrics.dieLipRatio;
    final radius = Radius.circular(BoardMetrics.dieRadius(s));

    final footprint = Rect.fromLTWH(left, top, s, s);
    final face = Rect.fromLTRB(left, top, left + s, top + s - lip);
    final faceRRect = RRect.fromRectAndRadius(face, radius);
    final baseRRect = RRect.fromRectAndRadius(footprint, radius);

    if (kind == DieKind.ghost) {
      _paintGhost(canvas, baseRRect, faceRRect, s);
      return;
    }

    if (dragging) {
      _fill.color = GameColors.dieLiftShadow;
      canvas.drawRRect(baseRRect.shift(Offset(0, s * 0.06)), _fill);
    } else {
      // Soft contact shadow only on the lip, never on the face.
      _fill.color = GameColors.dieShadow;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            left + s * 0.05,
            top + s * 0.9,
            left + s * 0.95,
            top + s,
          ).shift(const Offset(0, 2)),
          radius,
        ),
        _fill,
      );
    }

    _fill.shader = null;
    _fill.color = switch (kind) {
      DieKind.locked => GameColors.dieLockedLip,
      DieKind.decoy => GameColors.dieDecoyLip,
      _ => GameColors.dieLip,
    };
    canvas.drawRRect(baseRRect, _fill);

    _fill
      ..shader = switch (kind) {
        DieKind.locked => GameGradients.dieLocked,
        DieKind.decoy => GameGradients.dieDecoy,
        _ => GameGradients.dieFace,
      }.createShader(face)
      ..color = const Color(0xFFFFFFFF);
    canvas.drawRRect(faceRRect, _fill);
    _fill.shader = null;

    _stroke
      ..shader = null
      ..strokeWidth = s * BoardMetrics.dieEdgeRatio
      ..color = switch (kind) {
        DieKind.locked => GameColors.dieLockedLip,
        DieKind.decoy => GameColors.dieDecoyEdge,
        _ => GameColors.dieEdge,
      };
    canvas.drawRRect(faceRRect.deflate(s * BoardMetrics.dieEdgeRatio), _stroke);

    // Gloss strip across the top third of the face.
    final glossRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        face.left + s * BoardMetrics.glossInsetRatio,
        face.top + s * 0.09,
        face.width - s * BoardMetrics.glossInsetRatio * 2,
        face.height * BoardMetrics.glossHeightRatio,
      ),
      Radius.circular(s * 0.12),
    );
    _gloss.shader = AppGradients.gloss.createShader(glossRect.outerRect);
    canvas.drawRRect(glossRect, _gloss);
    _gloss.shader = null;

    _paintPips(canvas, face, s);
  }

  void _paintPips(Canvas canvas, Rect face, double s) {
    final margin = s * BoardMetrics.dieMarginRatio;
    final radius = s * BoardMetrics.pipRadiusRatio;
    final color = switch (kind) {
      DieKind.locked => GameColors.dieLockedPip,
      _ => value == 1 ? GameColors.pipRed : GameColors.pip,
    };

    final inner = Rect.fromLTRB(
      face.left + margin,
      face.top + margin,
      face.right - margin,
      face.bottom - margin,
    );

    for (final unit in DiePips.positions(value)) {
      final center = Offset(
        inner.left + unit.dx * inner.width,
        inner.top + unit.dy * inner.height,
      );

      // Contact shadow under the pip.
      _pipPaint.color = GameColors.pip.withValues(alpha: 0.16);
      canvas.drawCircle(center.translate(0, radius * 0.35), radius, _pipPaint);

      _pipPaint.color = color;
      canvas.drawCircle(center, radius, _pipPaint);

      // Tiny highlight gives the pip a drilled, painted look.
      _pipPaint.color = GameColors.pipHighlight;
      canvas.drawCircle(
        center.translate(-radius * 0.3, -radius * 0.3),
        radius * 0.34,
        _pipPaint,
      );
    }
  }

  void _paintGhost(Canvas canvas, RRect base, RRect face, double s) {
    _fill
      ..shader = null
      ..color = GameColors.dieGhostFill;
    canvas.drawRRect(base, _fill);

    _stroke
      ..shader = null
      ..strokeWidth = s * 0.035
      ..color = GameColors.dieGhostLine;
    canvas.drawRRect(face.deflate(s * 0.02), _stroke);

    final margin = s * 0.2;
    final inner = Rect.fromLTRB(
      face.left + margin,
      face.top + margin,
      face.right - margin,
      face.bottom - margin,
    );
    _pipPaint.color = GameColors.dieGhostPip;
    for (final unit in DiePips.positions(value)) {
      canvas.drawCircle(
        Offset(
          inner.left + unit.dx * inner.width,
          inner.top + unit.dy * inner.height,
        ),
        s * BoardMetrics.pipRadiusRatio * 0.85,
        _pipPaint,
      );
    }
  }

  @override
  bool shouldRepaint(DiePainter old) =>
      old.value != value || old.kind != kind || old.dragging != dragging;
}
