import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Paints the floating bokeh circles and soft dice silhouettes.
///
/// Positions are normalised so the painter works at any aspect ratio. The
/// painter is intentionally cheap: 9 blurred circles and 3 rounded dice, no
/// save layers beyond one clip-free pass.
class BokehPainter extends CustomPainter {
  const BokehPainter({required this.progress});

  /// 0..1 loop position.
  final double progress;

  static const List<(double, double, double, double, double)> _bokeh = [
    (0.12, 0.18, 46, 0.0, 0.35),
    (0.82, 0.10, 34, 0.15, 0.30),
    (0.55, 0.30, 22, 0.3, 0.26),
    (0.28, 0.45, 30, 0.45, 0.22),
    (0.90, 0.55, 42, 0.6, 0.24),
    (0.10, 0.68, 26, 0.75, 0.20),
    (0.48, 0.78, 54, 0.85, 0.22),
    (0.76, 0.88, 30, 0.55, 0.18),
    (0.22, 0.92, 38, 0.35, 0.20),
  ];

  static const List<(double, double, double, int, double)> _dice = [
    (0.70, 0.24, 64, 5, 0.22),
    (0.18, 0.30, 44, 2, -0.35),
    (0.62, 0.70, 52, 4, 0.5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;

    for (final (nx, ny, radius, phase, alpha) in _bokeh) {
      final dx = math.cos(t + phase * 2 * math.pi) * radius * 0.55;
      final dy = math.sin(t * 0.8 + phase * 2 * math.pi) * radius * 0.9;
      final center = Offset(nx * size.width + dx, ny * size.height + dy);
      // Soft edge from a radial gradient instead of MaskFilter.blur: visually
      // identical for bokeh, and far cheaper every frame.
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            [
              AppColors.white.withValues(alpha: alpha),
              AppColors.white.withValues(alpha: alpha * 0.55),
              AppColors.white.withValues(alpha: 0),
            ],
            const [0.0, 0.72, 1.0],
          ),
      );
    }

    for (final (nx, ny, dimension, value, rotation) in _dice) {
      final dy = math.sin(t * 0.6 + nx * 6) * 10;
      canvas.save();
      canvas.translate(nx * size.width, ny * size.height + dy);
      canvas.rotate(rotation);
      _paintDiceSilhouette(canvas, dimension, value);
      canvas.restore();
    }
  }

  void _paintDiceSilhouette(Canvas canvas, double s, int value) {
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s, height: s),
      Radius.circular(s * 0.24),
    );
    canvas.drawRRect(
      body,
      Paint()..color = AppColors.white.withValues(alpha: 0.22),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, s * 0.045)
        ..color = AppColors.white.withValues(alpha: 0.35),
    );

    final pip = Paint()..color = AppColors.white.withValues(alpha: 0.3);
    final offsets = _pipOffsets(value);
    for (final offset in offsets) {
      canvas.drawCircle(offset * (s * 0.5), s * 0.075, pip);
    }
  }

  List<Offset> _pipOffsets(int value) {
    return switch (value) {
      1 => const [Offset(0, 0)],
      2 => const [Offset(-0.45, -0.45), Offset(0.45, 0.45)],
      3 => const [
          Offset(-0.5, -0.5),
          Offset(0, 0),
          Offset(0.5, 0.5),
        ],
      4 => const [
          Offset(-0.45, -0.45),
          Offset(0.45, -0.45),
          Offset(-0.45, 0.45),
          Offset(0.45, 0.45),
        ],
      5 => const [
          Offset(-0.5, -0.5),
          Offset(0.5, -0.5),
          Offset(0, 0),
          Offset(-0.5, 0.5),
          Offset(0.5, 0.5),
        ],
      _ => const [
          Offset(-0.45, -0.55),
          Offset(0.45, -0.55),
          Offset(-0.45, 0),
          Offset(0.45, 0),
          Offset(-0.45, 0.55),
          Offset(0.45, 0.55),
        ],
    };
  }

  @override
  bool shouldRepaint(BokehPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
