import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';

/// Static sky: one soft gradient plus a few very faint flat shapes.
///
/// No animation, no blur, no per-frame painting. The whole scene is one
/// [RepaintBoundary], so the background costs a single paint on first frame.
class GameBackground extends StatelessWidget {
  const GameBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: AppGradients.sky),
        child: CustomPaint(
          painter: _SkyShapesPainter(),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _SkyShapesPainter extends CustomPainter {
  const _SkyShapesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;

    // Two large faint circles and one soft rounded square. Flat fills only.
    paint.color = AppColors.white.withValues(alpha: 0.35);
    canvas.drawCircle(Offset(size.width * 0.12, size.height * 0.18), 64, paint);
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.62), 48, paint);

    paint.color = AppColors.white.withValues(alpha: 0.22);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.62,
          size.height * 0.1,
          size.width * 0.34,
          size.width * 0.34,
        ),
        const Radius.circular(36),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_SkyShapesPainter old) => false;
}
