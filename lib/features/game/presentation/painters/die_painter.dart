import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../../core/theme/app_game_colors.dart';
import '../models/die_visual.dart';
import 'board_metrics.dart';
import 'die_lift.dart';

/// Pip positions for a face, in unit coordinates (0..1) of the die face.
///
/// Seven-segment style 3x3 grid: values 2, 3 and 6 read as diagonals and
/// columns, so every face is unambiguous at small sizes.
abstract final class DiePips {
  static const List<Offset> _center = [Offset(0.5, 0.5)];
  static const List<Offset> _two = [Offset(0.28, 0.28), Offset(0.72, 0.72)];
  static const List<Offset> _three = [
    Offset(0.28, 0.28),
    Offset(0.5, 0.5),
    Offset(0.72, 0.72),
  ];
  static const List<Offset> _four = [
    Offset(0.28, 0.28),
    Offset(0.72, 0.28),
    Offset(0.28, 0.72),
    Offset(0.72, 0.72),
  ];
  static const List<Offset> _five = [
    Offset(0.28, 0.28),
    Offset(0.72, 0.28),
    Offset(0.5, 0.5),
    Offset(0.28, 0.72),
    Offset(0.72, 0.72),
  ];
  static const List<Offset> _six = [
    Offset(0.28, 0.28),
    Offset(0.28, 0.5),
    Offset(0.28, 0.72),
    Offset(0.72, 0.28),
    Offset(0.72, 0.5),
    Offset(0.72, 0.72),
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

/// The face colour of a die. A locked die keeps the normal face: only the
/// corner badge tells the states apart, so colour is not the only signal.
Color dieFaceColorFor(DieKind kind) => switch (kind) {
  DieKind.decoy => GameColors.dieDecoyFace,
  DieKind.ghost => GameColors.dieGhostFill,
  DieKind.locked || DieKind.hint || DieKind.normal => GameColors.dieFace,
};

/// Paints one die: a rounded face with flat pips, over a beige side lip.
///
/// The lip is thin at rest and thicker as the die lifts, so a picked-up die
/// reads as a solid block seen from above. No gloss, no inner shadow.
class DiePainter extends CustomPainter {
  DiePainter({
    required this.value,
    required this.kind,
    this.dragging = false,
    this.lift = 0,
  });

  final int value;
  final DieKind kind;

  /// A die under the finger draws with a full lift and no animation.
  final bool dragging;

  /// 0 resting, 1 fully lifted. Drives the beige side thickness.
  final double lift;

  final Paint _fill = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.fill;

  double get _effectiveLift => dragging ? 1 : lift;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final left = (size.width - s) / 2;
    final top = (size.height - s) / 2;

    // The die is seen from above: a square face with a beige side below it.
    // Face and side together fill the box, so the die stays centred.
    final lip = s * DieLift.lipRatio(_effectiveLift);
    final faceSide = math.max(s - lip, 1.0);
    final radius = Radius.circular(BoardMetrics.dieRadius(faceSide));

    if (lip > 0.01) {
      final lipRect = Rect.fromLTWH(left, top + lip, faceSide, faceSide);
      _fill.color = _lipColorFor(kind);
      canvas.drawRRect(
        RRect.fromRectAndRadius(lipRect, radius),
        _fill,
      );
    }

    final face = Rect.fromLTWH(left, top, faceSide, faceSide);
    _fill.color = dieFaceColorFor(kind);
    canvas.drawRRect(RRect.fromRectAndRadius(face, radius), _fill);

    _paintPips(canvas, face, faceSide);
  }

  void _paintPips(Canvas canvas, Rect face, double s) {
    final margin = s * BoardMetrics.dieMarginRatio;
    final radius = s * BoardMetrics.pipRadiusRatio;
    final color = switch (kind) {
      DieKind.decoy => GameColors.dieDecoyPip,
      DieKind.ghost => GameColors.dieGhostPip,
      DieKind.locked => value == 1 ? GameColors.diePipRed : GameColors.diePip,
      DieKind.hint || DieKind.normal =>
        value == 1 ? GameColors.diePipRed : GameColors.diePip,
    };

    final inner = Rect.fromLTRB(
      face.left + margin,
      face.top + margin,
      face.right - margin,
      face.bottom - margin,
    );

    _fill.color = color;
    for (final unit in DiePips.positions(value)) {
      final center = Offset(
        inner.left + unit.dx * inner.width,
        inner.top + unit.dy * inner.height,
      );
      canvas.drawCircle(center, radius, _fill);
    }
  }

  Color _lipColorFor(DieKind kind) => switch (kind) {
    DieKind.decoy => GameColors.dieDecoyLip,
    DieKind.ghost => GameColors.dieGhostLip,
    DieKind.locked || DieKind.hint || DieKind.normal => GameColors.dieLip,
  };

  @override
  bool shouldRepaint(DiePainter old) =>
      old.value != value ||
      old.kind != kind ||
      old.dragging != dragging ||
      old.lift != lift;
}
