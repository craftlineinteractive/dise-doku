import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../../../../core/theme/app_game_colors.dart';
import 'die_lift.dart';

/// The soft ellipse under a lifted die.
///
/// A radial gradient from navy-grey to transparent, drawn with one cached
/// shader per size. No blur filter and no saveLayer: the fade is the gradient
/// itself. The shadow stays on the surface, so it does not move up with the
/// die.
class GroundShadowPainter extends CustomPainter {
  GroundShadowPainter({
    required this.dieSize,
    required this.opacity,
    this.scale = 1,
    this.centerY,
  });

  /// Size of the die that casts the shadow.
  final double dieSize;

  /// 0..1: no shadow at rest, the full shadow when the die is lifted.
  final double opacity;

  /// Shrinks the shadow while the die sits close to the surface.
  final double scale;

  /// Vertical centre of the ellipse in the painter's box. Defaults to the
  /// bottom edge of the die, which is where a resting die meets the floor.
  final double? centerY;

  static final Map<int, ui.Gradient> _shaders = {};

  @override
  void paint(Canvas canvas, Size size) {
    final a = opacity.clamp(0.0, 1.0);
    if (a <= 0.001) return;

    final width = DieLift.shadowWidth(dieSize) * scale;
    final height = DieLift.shadowHeight(dieSize) * scale;
    if (width <= 0 || height <= 0) return;

    final center = Offset(size.width / 2, centerY ?? size.height);
    final radius = width / 2;
    final shader = _shaderFor(radius);

    final paint = Paint()
      ..isAntiAlias = true
      ..shader = shader
      ..colorFilter = ColorFilter.mode(
        Color.fromRGBO(255, 255, 255, a),
        BlendMode.modulate,
      );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1, height / width);
    canvas.drawCircle(Offset.zero, radius, paint);
    canvas.restore();
  }

  /// Sizes are snapped to whole pixels so a resize records one new shader.
  static ui.Gradient _shaderFor(double radius) {
    final key = (radius * 4).round();
    final cached = _shaders[key];
    if (cached != null) return cached;
    final r = key / 4;
    final gradient = ui.Gradient.radial(
      Offset.zero,
      r,
      [
        GameColors.dieGroundShadow.withValues(alpha: DieLift.shadowAlpha),
        GameColors.dieGroundShadow.withValues(alpha: 0),
      ],
      const [0.0, 1.0],
    );
    _shaders[key] = gradient;
    return gradient;
  }

  @override
  bool shouldRepaint(GroundShadowPainter old) =>
      old.dieSize != dieSize ||
      old.opacity != opacity ||
      old.scale != scale ||
      old.centerY != centerY;
}
