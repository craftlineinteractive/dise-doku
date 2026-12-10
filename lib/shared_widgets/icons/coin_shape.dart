import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// A flat coin: one circle, a lighter mark, no gloss.
class CoinShape extends StatelessWidget {
  const CoinShape({super.key, this.size = 24, this.color = AppColors.gold});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _CoinPainter(color)),
      ),
    );
  }
}

class _CoinPainter extends CustomPainter {
  const _CoinPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(s / 2, s / 2);

    canvas.drawCircle(center, s * 0.48, Paint()..color = color);

    // Inner dot mark, flat.
    canvas.drawCircle(
      center,
      s * 0.28,
      Paint()..color = Color.lerp(color, AppColors.white, 0.35)!,
    );
    canvas.drawCircle(
      center,
      s * 0.13,
      Paint()..color = Color.lerp(color, AppColors.navy, 0.22)!,
    );
  }

  @override
  bool shouldRepaint(_CoinPainter oldDelegate) => oldDelegate.color != color;
}
