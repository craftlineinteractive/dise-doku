import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// A flat rounded die with pips, drawn in code.
/// Reused by the dev gallery; real dice art lives in the game layer.
class DiceShape extends StatelessWidget {
  const DiceShape({
    super.key,
    this.size = 48,
    this.value = 6,
    this.rotation = 0,
    this.silhouette = false,
  });

  final double size;
  final int value;
  final double rotation;

  /// When true the die is painted as a flat translucent shape (background use).
  final bool silhouette;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Transform.rotate(
        angle: rotation,
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: DicePainter(value: value, silhouette: silhouette),
          ),
        ),
      ),
    );
  }
}

class DicePainter extends CustomPainter {
  const DicePainter({required this.value, this.silhouette = false});

  final int value;
  final bool silhouette;

  static const Map<int, List<(double, double)>> _pips = {
    1: [(0.5, 0.5)],
    2: [(0.28, 0.28), (0.72, 0.72)],
    3: [(0.26, 0.26), (0.5, 0.5), (0.74, 0.74)],
    4: [(0.28, 0.28), (0.72, 0.28), (0.28, 0.72), (0.72, 0.72)],
    5: [
      (0.27, 0.27),
      (0.73, 0.27),
      (0.5, 0.5),
      (0.27, 0.73),
      (0.73, 0.73),
    ],
    6: [
      (0.28, 0.24),
      (0.72, 0.24),
      (0.28, 0.5),
      (0.72, 0.5),
      (0.28, 0.76),
      (0.72, 0.76),
    ],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.04, s * 0.04, s * 0.92, s * 0.92),
      Radius.circular(s * 0.24),
    );

    if (silhouette) {
      canvas.drawRRect(
        body,
        Paint()..color = AppColors.white.withValues(alpha: 0.45),
      );
      return;
    }

    canvas.drawRRect(body, Paint()..color = AppColors.cream);

    final pipPaint = Paint()..color = AppColors.navy;
    final pips = _pips[value.clamp(1, 6)] ?? _pips[1]!;
    for (final (x, y) in pips) {
      canvas.drawCircle(Offset(s * x, s * y), s * 0.075, pipPaint);
    }
  }

  @override
  bool shouldRepaint(DicePainter old) =>
      old.value != value || old.silhouette != silhouette;
}
