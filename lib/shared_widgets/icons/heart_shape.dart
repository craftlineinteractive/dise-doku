import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// A flat heart drawn in code. Filled = solid red; empty = soft white-grey.
class HeartShape extends StatelessWidget {
  const HeartShape({
    super.key,
    this.size = 32,
    this.filled = true,
  });

  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _HeartPainter(filled: filled)),
      ),
    );
  }
}

Path heartPath(Size size) {
  final w = size.width;
  final h = size.height;
  return Path()
    ..moveTo(w * 0.5, h * 0.28)
    ..cubicTo(w * 0.5, h * 0.08, w * 0.16, h * 0.0, w * 0.07, h * 0.26)
    ..cubicTo(-w * 0.02, h * 0.5, w * 0.24, h * 0.72, w * 0.5, h * 0.96)
    ..cubicTo(w * 0.76, h * 0.72, w * 1.02, h * 0.5, w * 0.93, h * 0.26)
    ..cubicTo(w * 0.84, h * 0.0, w * 0.5, h * 0.08, w * 0.5, h * 0.28)
    ..close();
}

class _HeartPainter extends CustomPainter {
  const _HeartPainter({required this.filled});

  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      heartPath(size),
      Paint()
        ..color = filled
            ? AppColors.red
            : AppColors.navy.withValues(alpha: 0.18),
    );
  }

  @override
  bool shouldRepaint(_HeartPainter old) => old.filled != filled;
}
