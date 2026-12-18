import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../domain/map_config.dart';
import '../../domain/path_geometry.dart';
import '../../domain/section_theme.dart';

/// Paints one chunk's background gradient slice and its flat decor.
///
/// The static picture is cached per (section, chunk, width) in a small LRU of
/// [MapConfig.pictureCacheLimit] entries, so scrolling replays a picture.
class MapBackgroundPainter extends CustomPainter {
  const MapBackgroundPainter({
    required this.chunkIndex,
    required this.theme,
    required this.width,
  });

  final int chunkIndex;
  final SectionTheme theme;
  final double width;

  static final Map<String, ui.Picture> _cache = {};
  static final List<String> _order = [];

  static int cacheHits = 0;
  static int cacheMisses = 0;

  static void clearCache() {
    for (final picture in _cache.values) {
      picture.dispose();
    }
    _cache.clear();
    _order.clear();
    cacheHits = 0;
    cacheMisses = 0;
  }

  static String keyFor(int section, int chunk, double width) =>
      '$section|$chunk|${width.round()}';

  static ui.Picture pictureFor(
    int chunkIndex,
    SectionTheme theme,
    double width,
  ) {
    final key = keyFor(theme.section, chunkIndex, width);
    final cached = _cache[key];
    if (cached != null) {
      cacheHits++;
      _order.remove(key);
      _order.add(key);
      return cached;
    }
    cacheMisses++;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = Size(width, MapConfig.chunkHeight);
    _paintSlice(canvas, size, chunkIndex, theme, width);
    final picture = recorder.endRecording();
    _cache[key] = picture;
    _order.add(key);
    while (_order.length > MapConfig.pictureCacheLimit) {
      final oldest = _order.removeAt(0);
      _cache.remove(oldest)?.dispose();
    }
    return picture;
  }

  static void _paintSlice(
    Canvas canvas,
    Size size,
    int chunkIndex,
    SectionTheme theme,
    double width,
  ) {
    final chunkInSection = chunkIndex % MapConfig.chunksPerSection;
    final t = chunkInSection / (MapConfig.chunksPerSection - 1);
    final Color top;
    final Color bottom;
    if (t < 0.35) {
      top = Color.lerp(theme.bgTop, theme.bgMid, (t * 2).clamp(0.0, 1.0))!;
      bottom = Color.lerp(
        theme.bgTop,
        theme.bgMid,
        ((t + 0.12) * 2).clamp(0.0, 1.0),
      )!;
    } else {
      top = Color.lerp(theme.bgMid, theme.bgBottom, ((t - 0.35) * 1.5).clamp(0.0, 1.0))!;
      bottom = Color.lerp(
        theme.bgMid,
        theme.bgBottom,
        ((t + 0.12 - 0.35) * 1.5).clamp(0.0, 1.0),
      )!;
    }
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, 0),
          Offset(0, size.height),
          [top, bottom],
        ),
    );

    // Flat decor in the side margins with road clearance.
    final rng = _DecorRng(PathGeometry.chunkSeed(
      theme.section,
      chunkIndex,
      theme.variantSeed,
    ));
    final kinds = theme.decorKinds;
    final centerX = width * 0.5;
    var placed = 0;
    for (var attempt = 0;
        attempt < theme.decorCount * 8 && placed < theme.decorCount;
        attempt++) {
      final kind = kinds[rng.nextBelow(kinds.length)];
      final side = attempt.isEven ? -1.0 : 1.0;
      final lane = width * (0.16 + 0.26 * rng.nextDouble());
      var x = side < 0 ? centerX - lane : centerX + lane;
      x = x.clamp(18.0, width - 18.0);
      final y = 28 + (size.height - 56) * rng.nextDouble();
      final scale = 0.72 + rng.nextDouble() * 0.44;
      // Keep clear of the road and nodes.
      if (!_clearOfRoad(x, y, chunkIndex, theme, width, size, 34 * scale)) {
        continue;
      }
      placed++;
      _drawDecor(
        canvas,
        kind: kind,
        center: Offset(x, y),
        scale: scale,
        theme: theme,
        rng: rng,
      );
    }
  }

  static bool _clearOfRoad(
    double x,
    double y,
    int chunkIndex,
    SectionTheme theme,
    double width,
    Size size,
    double radius,
  ) {
    final bounds = PathGeometry.chunkBounds(chunkIndex);
    final target = Offset(x, y);
    final needed = MapConfig.roadClearanceForDecor + radius;
    // Check nearby segment samples once per level inside the chunk.
    for (var level = bounds.firstLevel - 1;
        level <= bounds.lastLevel + 1;
        level++) {
      if (level < 1 || level > MapConfig.totalLevels) continue;
      final center = PathGeometry.nodeCenter(level, width);
      final local = Offset(center.dx, bounds.yTop - center.dy);
      if ((local - target).distance < needed + MapConfig.nodeSize / 2) {
        return false;
      }
    }
    for (var seg = bounds.firstLevel - 1;
        seg <= bounds.lastLevel;
        seg++) {
      if (seg < 1 || seg >= MapConfig.totalLevels) continue;
      for (final t in const [0.25, 0.5, 0.75]) {
        final p = PathGeometry.segmentPoint(seg, t, width);
        final local = Offset(p.dx, bounds.yTop - p.dy);
        if ((local - target).distance < needed) return false;
      }
    }
    return true;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final picture = pictureFor(chunkIndex, theme, width);
    canvas.drawPicture(picture);
  }

  @override
  bool shouldRepaint(MapBackgroundPainter old) =>
      old.chunkIndex != chunkIndex ||
      old.width != width ||
      old.theme.section != theme.section;
}

class _DecorRng {
  _DecorRng(int seed) : _state = (seed & 0x7FFFFFFF) == 0 ? 1 : seed & 0x7FFFFFFF;
  int _state;

  int nextInt() {
    var x = _state;
    x ^= (x << 13) & 0x7FFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0x7FFFFFFF;
    _state = x & 0x7FFFFFFF;
    return _state;
  }

  int nextBelow(int max) => max <= 0 ? 0 : nextInt() % max;
  double nextDouble() => nextInt() / 2147483648.0;
}

/// Draws one flat decor shape. Only solid fills, no borders, no blur.
void _drawDecor(
  Canvas canvas, {
  required DecorKind kind,
  required Offset center,
  required double scale,
  required SectionTheme theme,
  required _DecorRng rng,
}) {
  final paint = Paint()..isAntiAlias = true;
  final c = center;
  final s = scale;
  Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
  final primary = theme.decorColor;
  final alt = theme.decorAltColor;

  final dark = mix(theme.hillColor, kMapInk, 0.25);
  final light = mix(theme.decorColor, kMapCream, 0.5);

  void circle(Offset at, double r, Color color) {
    canvas.drawCircle(at, r * s, paint..color = color);
  }

  void rr(Rect rect, double radius, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius * s)),
      paint..color = color,
    );
  }

  Offset p(double dx, double dy) => Offset(c.dx + dx * s, c.dy + dy * s);

  switch (kind) {
    case DecorKind.tree:
      circle(p(0, -6), 17, primary);
      circle(p(-10, 0), 12, alt);
      circle(p(11, 2), 11, alt);
      rr(Rect.fromCenter(center: p(0, 16), width: 8, height: 18), 3, dark);
    case DecorKind.flower:
      for (var i = 0; i < 5; i++) {
        final a = i * 1.2566 + rng.nextDouble();
        circle(p(8 * math.cos(a), 8 * math.sin(a) - 4), 6, light);
      }
      circle(p(0, -4), 5, primary);
      rr(Rect.fromCenter(center: p(0, 12), width: 3, height: 16), 2, dark);
    case DecorKind.hill:
      circle(p(-10, 18), 34, theme.hillColor);
      circle(p(18, 22), 26, mix(theme.hillColor, light, 0.3));
    case DecorKind.cloud:
      circle(p(-12, 0), 12, kMapCream.withValues(alpha: 0.85));
      circle(p(2, -6), 15, kMapCream.withValues(alpha: 0.9));
      circle(p(15, 1), 11, kMapCream.withValues(alpha: 0.85));
      rr(Rect.fromCenter(center: p(1, 8), width: 42, height: 12), 6,
          kMapCream.withValues(alpha: 0.85));
    case DecorKind.wave:
      for (var row = 0; row < 3; row++) {
        final y = -12.0 + row * 11;
        for (var i = -2; i <= 2; i++) {
          circle(p(i * 11, y + (i.isEven ? 0 : -3)), 6,
              row.isEven ? primary : light);
        }
      }
    case DecorKind.palm:
      rr(Rect.fromCenter(center: p(0, 6), width: 7, height: 40), 3, dark);
      for (var i = 0; i < 5; i++) {
        final a = -2.6 + i * 0.8;
        circle(p(18 * math.cos(a), -14 + 12 * math.sin(a)), 10, i.isEven ? primary : alt);
      }
      circle(p(0, -18), 5, dark);
    case DecorKind.shell:
      circle(p(0, 0), 14, light);
      circle(p(0, 2), 9, primary);
      circle(p(0, 4), 4, alt);
    case DecorKind.boat:
      final hull = Path()
        ..moveTo(c.dx - 22 * s, c.dy)
        ..lineTo(c.dx + 22 * s, c.dy)
        ..lineTo(c.dx + 13 * s, c.dy + 12 * s)
        ..lineTo(c.dx - 13 * s, c.dy + 12 * s)
        ..close();
      canvas.drawPath(hull, paint..color = dark);
      final sail = Path()
        ..moveTo(c.dx, c.dy - 26 * s)
        ..lineTo(c.dx + 16 * s, c.dy - 3 * s)
        ..lineTo(c.dx, c.dy - 3 * s)
        ..close();
      canvas.drawPath(sail, paint..color = light);
      rr(Rect.fromCenter(center: p(0, -4), width: 3, height: 48), 2, alt);
    case DecorKind.pine:
      for (var i = 0; i < 3; i++) {
        final y = -18.0 + i * 11;
        final w = 14.0 + i * 8;
        final tri = Path()
          ..moveTo(c.dx, c.dy + (y - 16) * s)
          ..lineTo(c.dx + w * s, c.dy + (y + 8) * s)
          ..lineTo(c.dx - w * s, c.dy + (y + 8) * s)
          ..close();
        canvas.drawPath(tri, paint..color = i.isEven ? primary : alt);
      }
      rr(Rect.fromCenter(center: p(0, 24), width: 8, height: 14), 3, dark);
    case DecorKind.mushroom:
      circle(p(0, -4), 16, primary);
      rr(Rect.fromCenter(center: p(0, 12), width: 11, height: 20), 5, light);
      circle(p(-6, -6), 4, kMapCream);
      circle(p(6, -2), 3, kMapCream);
    case DecorKind.log:
      rr(Rect.fromCenter(center: p(0, 0), width: 42, height: 16), 8, dark);
      circle(p(-17, 0), 8, light);
      circle(p(-17, 0), 4, alt);
    case DecorKind.snowCap:
      circle(p(-12, 14), 22, light);
      circle(p(12, 14), 22, mix(light, primary, 0.35));
      circle(p(0, -6), 15, kMapCream);
      circle(p(-10, 2), 9, kMapCream);
    case DecorKind.snowman:
      circle(p(0, 12), 16, kMapCream);
      circle(p(0, -8), 11, kMapCream);
      circle(p(-4, -10), 2, dark);
      circle(p(4, -10), 2, dark);
      rr(Rect.fromCenter(center: p(0, 16), width: 38, height: 5), 2, primary);
    case DecorKind.flake:
      final line = Paint()
        ..color = light
        ..strokeWidth = 3 * s
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 3; i++) {
        final a = i * 1.0472;
        canvas.drawLine(
          p(-15 * math.cos(a), -15 * math.sin(a)),
          p(15 * math.cos(a), 15 * math.sin(a)),
          line,
        );
      }
    case DecorKind.cactus:
      rr(Rect.fromCenter(center: p(0, 2), width: 14, height: 44), 7, primary);
      rr(Rect.fromCenter(center: p(-11, -2), width: 22, height: 10), 5, alt);
      rr(Rect.fromCenter(center: p(-16, -9), width: 8, height: 18), 4, alt);
      rr(Rect.fromCenter(center: p(11, 4), width: 20, height: 10), 5, alt);
      rr(Rect.fromCenter(center: p(16, -3), width: 8, height: 16), 4, alt);
    case DecorKind.dune:
      circle(p(-16, 18), 36, theme.hillColor);
      circle(p(22, 24), 30, mix(theme.hillColor, light, 0.35));
    case DecorKind.sun:
      circle(p(0, 0), 18, theme.decorColor);
      for (var i = 0; i < 8; i++) {
        final a = i * 0.7854;
        circle(p(25 * math.cos(a), 25 * math.sin(a)), 4, light);
      }
    case DecorKind.blossomTree:
      circle(p(0, -8), 18, primary);
      circle(p(-12, -2), 12, light);
      circle(p(12, 0), 12, light);
      rr(Rect.fromCenter(center: p(0, 18), width: 8, height: 18), 3, dark);
      circle(p(-8, -14), 3, kMapCream);
      circle(p(9, -8), 3, kMapCream);
    case DecorKind.petal:
      circle(p(0, 0), 11, light);
      circle(p(6, 5), 6, primary);
    case DecorKind.lantern:
      rr(Rect.fromCenter(center: p(0, -4), width: 20, height: 26), 9, primary);
      rr(Rect.fromCenter(center: p(0, -20), width: 12, height: 5), 2, dark);
      rr(Rect.fromCenter(center: p(0, 12), width: 12, height: 5), 2, dark);
      circle(p(0, -4), 5, kMapCream);
    case DecorKind.rainbowArc:
      for (var i = 0; i < 4; i++) {
        final line = Paint()
          ..color = [
            theme.traveledColor,
            theme.decorColor,
            theme.gateColor,
            theme.pathColor,
          ][i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * s
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCircle(center: p(0, 18), radius: (30 - i * 6) * s),
          3.14159,
          3.14159,
          false,
          line,
        );
      }
    case DecorKind.star:
      final path = Path();
      for (var i = 0; i < 10; i++) {
        final r = i.isEven ? 15.0 : 7.0;
        final a = -1.5708 + i * 0.6283;
        final pt = p(r * math.cos(a), r * math.sin(a));
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint..color = primary);
    case DecorKind.crystal:
      final shard = Path()
        ..moveTo(c.dx, c.dy - 26 * s)
        ..lineTo(c.dx + 14 * s, c.dy - 2 * s)
        ..lineTo(c.dx + 8 * s, c.dy + 22 * s)
        ..lineTo(c.dx - 8 * s, c.dy + 22 * s)
        ..lineTo(c.dx - 14 * s, c.dy - 2 * s)
        ..close();
      canvas.drawPath(shard, paint..color = primary);
      final inner = Path()
        ..moveTo(c.dx, c.dy - 26 * s)
        ..lineTo(c.dx + 14 * s, c.dy - 2 * s)
        ..lineTo(c.dx + 2 * s, c.dy + 4 * s)
        ..close();
      canvas.drawPath(inner, paint..color = light);
    case DecorKind.rock:
      circle(p(-8, 4), 16, dark);
      circle(p(10, 8), 13, mix(dark, primary, 0.45));
      circle(p(0, -8), 10, primary);
    case DecorKind.glowDot:
      circle(p(0, 0), 6, light);
      circle(p(0, 0), 12, light.withValues(alpha: 0.35));
    case DecorKind.stalactite:
      final tri = Path()
        ..moveTo(c.dx - 13 * s, c.dy - 22 * s)
        ..lineTo(c.dx + 13 * s, c.dy - 22 * s)
        ..lineTo(c.dx, c.dy + 22 * s)
        ..close();
      canvas.drawPath(tri, paint..color = primary);
      circle(p(0, 10), 4, light);
    case DecorKind.leafTree:
      circle(p(0, -8), 18, primary);
      circle(p(-11, -2), 12, alt);
      circle(p(12, 0), 12, theme.decorColor);
      rr(Rect.fromCenter(center: p(0, 18), width: 8, height: 18), 3, dark);
    case DecorKind.pumpkin:
      circle(p(-9, 2), 13, primary);
      circle(p(9, 2), 13, primary);
      circle(p(0, 2), 15, theme.decorColor);
      rr(Rect.fromCenter(center: p(0, -14), width: 5, height: 10), 2, dark);
    case DecorKind.leaf:
      final leaf = Path()
        ..moveTo(c.dx - 14 * s, c.dy)
        ..quadraticBezierTo(c.dx, c.dy - 18 * s, c.dx + 14 * s, c.dy)
        ..quadraticBezierTo(c.dx, c.dy + 18 * s, c.dx - 14 * s, c.dy)
        ..close();
      canvas.drawPath(leaf, paint..color = primary);
    case DecorKind.moon:
      circle(p(0, 0), 19, kMapCream);
      circle(p(8, -4), 16, theme.bgTop);
  }
}

