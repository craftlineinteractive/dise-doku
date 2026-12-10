import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Code-drawn confetti used where a Lottie celebration would go.
///
/// The Lottie slot stays reserved: drop a `Lottie.asset` in here once a real
/// celebration file ships, and keep this as the fallback for missing assets.
class ConfettiLayer extends StatefulWidget {
  const ConfettiLayer({
    super.key,
    this.particleCount = 26,
    this.autoPlay = true,
  });

  final int particleCount;
  final bool autoPlay;

  @override
  State<ConfettiLayer> createState() => _ConfettiLayerState();
}

class _ConfettiLayerState extends State<ConfettiLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _ConfettiPainter(
              progress: _controller.value,
              count: widget.particleCount,
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress, required this.count});

  final double progress;
  final int count;

  static const List<Color> _colors = [
    AppColors.gold,
    AppColors.greenLight,
    AppColors.redLight,
    AppColors.blueLight,
    AppColors.white,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final paint = Paint()..isAntiAlias = true;
    for (var i = 0; i < count; i++) {
      final random = math.Random(i * 31 + 7);
      final x = random.nextDouble() * size.width;
      final drift = (random.nextDouble() - 0.5) * 40;
      final delay = random.nextDouble() * 0.35;
      final t = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final y = -20 + t * (size.height + 40);
      final fade = t < 0.75 ? 1.0 : (1 - t) / 0.25;
      paint.color = _colors[i % _colors.length].withValues(alpha: fade);

      final w = 6 + random.nextDouble() * 5;
      final h = 8 + random.nextDouble() * 6;
      canvas.save();
      canvas.translate(x + drift * t, y);
      canvas.rotate(t * math.pi * 3 + i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) =>
      old.progress != progress || old.count != count;
}
