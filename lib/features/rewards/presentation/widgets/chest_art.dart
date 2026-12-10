import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';

/// Small treasure chest drawn in code for the day-7 reward.
class ChestArt extends StatelessWidget {
  const ChestArt({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: const _ChestPainter()),
    );
  }
}

class _ChestPainter extends CustomPainter {
  const _ChestPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.08, s * 0.42, s * 0.84, s * 0.5),
      Radius.circular(s * 0.08),
    );
    final lid = RRect.fromRectAndCorners(
      Rect.fromLTWH(s * 0.08, s * 0.24, s * 0.84, s * 0.24),
      topLeft: Radius.circular(s * 0.3),
      topRight: Radius.circular(s * 0.3),
      bottomLeft: Radius.circular(s * 0.05),
      bottomRight: Radius.circular(s * 0.05),
    );

    final wood = Paint()..color = const Color(0xFFB4703A);
    final dark = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.07
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.navy;

    canvas.drawRRect(lid, wood);
    canvas.drawRRect(body, wood);
    canvas.drawRRect(lid, dark);
    canvas.drawRRect(body, dark);

    // Gold bands.
    final band = Paint()..color = AppColors.gold;
    canvas.drawRect(
      Rect.fromLTWH(s * 0.08, s * 0.44, s * 0.84, s * 0.08),
      band,
    );
    canvas.drawRect(
      Rect.fromLTWH(s * 0.44, s * 0.36, s * 0.12, s * 0.3),
      Paint()..color = AppColors.goldLight,
    );

    // Lock.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.43, s * 0.56, s * 0.14, s * 0.14),
        Radius.circular(s * 0.03),
      ),
      Paint()..color = AppColors.gold,
    );
  }

  @override
  bool shouldRepaint(_ChestPainter old) => false;
}
