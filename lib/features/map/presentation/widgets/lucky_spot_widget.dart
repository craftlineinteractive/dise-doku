import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/locale_override.dart';

/// One lucky spot on the road: a flat golden pip cluster, a tap target of
/// 48 dp, a bounce and sparkle burst when collected, and a dim empty marker
/// once taken.
class LuckySpotWidget extends StatefulWidget {
  const LuckySpotWidget({
    super.key,
    required this.found,
    required this.collectTrigger,
    required this.onTap,
  });

  final bool found;
  final int collectTrigger;
  final VoidCallback onTap;

  static const double tapSize = 48;

  @override
  State<LuckySpotWidget> createState() => _LuckySpotWidgetState();
}

class _LuckySpotWidgetState extends State<LuckySpotWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _collect = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  @override
  void didUpdateWidget(LuckySpotWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.collectTrigger != oldWidget.collectTrigger &&
        widget.found &&
        widget.collectTrigger > 0) {
      _collect.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _collect.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.mapLuckySpot;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.found ? null : widget.onTap,
        child: SizedBox.square(
          dimension: LuckySpotWidget.tapSize,
          child: AnimatedBuilder(
            animation: _collect,
            builder: (context, _) {
              final t = _collect.value;
              final scale = t == 0 || t == 1
                  ? 1.0
                  : 1 + 0.38 * math.sin(t * math.pi * 2).abs();
              return Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Transform.scale(
                    scale: scale,
                    child: CustomPaint(
                      size: const Size.square(30),
                      painter: _LuckySpotPainter(found: widget.found),
                    ),
                  ),
                  if (t > 0 && t < 1) ..._burst(t),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _burst(double t) {
    final out = <Widget>[];
    for (var i = 0; i < 6; i++) {
      final angle = i * math.pi / 3 + 0.4;
      final distance = 10 + 16 * t;
      out.add(
        Positioned(
          left: 24 + math.cos(angle) * distance - 4,
          top: 24 + math.sin(angle) * distance - 4,
          child: Opacity(
            opacity: (1 - t).clamp(0.0, 1.0),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: i.isEven ? AppColors.gold : AppColors.goldLight,
                borderRadius: const BorderRadius.all(Radius.circular(4)),
              ),
            ),
          ),
        ),
      );
    }
    return out;
  }
}

class _LuckySpotPainter extends CustomPainter {
  const _LuckySpotPainter({required this.found});

  final bool found;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(s / 2, s / 2);
    if (found) {
      // Dim empty marker: three quiet dots, still visible on the road.
      final paint = Paint()..color = AppColors.navy.withValues(alpha: 0.22);
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(
          Offset(c.dx + (i - 1) * s * 0.20, c.dy),
          s * 0.075,
          paint,
        );
      }
      return;
    }
    // Golden die face 5 with a small sparkle.
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: s * 0.86, height: s * 0.86),
      Radius.circular(s * 0.24),
    );
    canvas.drawRRect(body, Paint()..color = AppColors.gold);
    final pip = Paint()..color = AppColors.cream;
    final r = s * 0.075;
    for (final (dx, dy) in const [(-0.24, -0.24), (0.24, -0.24), (0, 0), (-0.24, 0.24), (0.24, 0.24)]) {
      canvas.drawCircle(Offset(c.dx + dx * s, c.dy + dy * s), r, pip);
    }
    // Four-point flat sparkle at the top right.
    final sparkle = Path();
    final sc = Offset(c.dx + s * 0.42, c.dy - s * 0.42);
    const arm = 0.15;
    const waist = 0.045;
    sparkle
      ..moveTo(sc.dx, sc.dy - s * arm)
      ..lineTo(sc.dx + s * waist, sc.dy - s * waist)
      ..lineTo(sc.dx + s * arm, sc.dy)
      ..lineTo(sc.dx + s * waist, sc.dy + s * waist)
      ..lineTo(sc.dx, sc.dy + s * arm)
      ..lineTo(sc.dx - s * waist, sc.dy + s * waist)
      ..lineTo(sc.dx - s * arm, sc.dy)
      ..lineTo(sc.dx - s * waist, sc.dy - s * waist)
      ..close();
    canvas.drawPath(sparkle, Paint()..color = AppColors.goldLight);
  }

  @override
  bool shouldRepaint(_LuckySpotPainter old) => old.found != found;
}

/// Tiny flat sparkle drawn in code for the header counter.
class MapSparkleGlyph extends StatelessWidget {
  const MapSparkleGlyph({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _SparklePainter(color)),
  );
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(s / 2, s / 2);
    final path = Path()
      ..moveTo(c.dx, 0)
      ..lineTo(c.dx + s * 0.14, c.dy - s * 0.14)
      ..lineTo(s, c.dy)
      ..lineTo(c.dx + s * 0.14, c.dy + s * 0.14)
      ..lineTo(c.dx, s)
      ..lineTo(c.dx - s * 0.14, c.dy + s * 0.14)
      ..lineTo(0, c.dy)
      ..lineTo(c.dx - s * 0.14, c.dy - s * 0.14)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.color != color;
}

