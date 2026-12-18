import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/locale_override.dart';

/// Floating flat circle with an up arrow. Appears when the current level is
/// off screen and scrolls the map back to it.
class GoToCurrentButton extends StatelessWidget {
  const GoToCurrentButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.mapGoToCurrent,
      child: ExcludeSemantics(
        child: GestureDetector(
          key: const ValueKey<String>('map-go-current'),
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: AppColors.navy,
                  shape: BoxShape.circle,
                ),
                child: CustomPaint(painter: _ArrowPainter()),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = AppColors.cream
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(w * 0.5, h * 0.68)
      ..lineTo(w * 0.5, h * 0.32)
      ..moveTo(w * 0.32, h * 0.49)
      ..lineTo(w * 0.5, h * 0.31)
      ..lineTo(w * 0.68, h * 0.49);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => false;
}
