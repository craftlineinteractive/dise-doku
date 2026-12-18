import 'package:flutter/widgets.dart';

import '../../domain/map_config.dart';
import '../../domain/path_geometry.dart';
import '../../domain/section_theme.dart';

/// Paints the road slice of one chunk: wide flat stroke, lighter inner dashed
/// line and the brighter traveled overlay up to the current level.
class MapPathPainter extends CustomPainter {
  const MapPathPainter({
    required this.chunkIndex,
    required this.width,
    required this.theme,
    required this.currentLevel,
  });

  final int chunkIndex;
  final double width;
  final SectionTheme theme;
  final int currentLevel;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = PathGeometry.chunkBounds(chunkIndex);
    Offset local(Offset mapPoint) =>
        Offset(mapPoint.dx, bounds.yTop - mapPoint.dy);

    final first = bounds.firstLevel;
    final last = bounds.lastLevel;
    final segStart = (first - 1).clamp(1, MapConfig.totalLevels - 1);
    final segEnd = last.clamp(1, MapConfig.totalLevels - 1);

    Path buildPath(int from, int to) {
      final path = Path();
      var started = false;
      for (var seg = from; seg <= to; seg++) {
        final pts = PathGeometry.splineSegment(seg, width).map(local).toList();
        if (!started) {
          path.moveTo(pts[0].dx, pts[0].dy);
          started = true;
        }
        path.cubicTo(
          pts[1].dx,
          pts[1].dy,
          pts[2].dx,
          pts[2].dy,
          pts[3].dx,
          pts[3].dy,
        );
      }
      return path;
    }

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final basePath = buildPath(segStart, segEnd);
    final road = Paint()
      ..color = theme.pathColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = MapConfig.pathWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    canvas.drawPath(basePath, road);

    final innerColor = Color.lerp(theme.pathColor, kMapCream, 0.42)!;
    _drawDashed(
      canvas,
      basePath,
      Paint()
        ..color = innerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = MapConfig.pathInnerWidth
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );

    final traveledEnd = (currentLevel - 1).clamp(1, MapConfig.totalLevels - 1);
    final from = segStart;
    final to = traveledEnd < segEnd ? traveledEnd : segEnd;
    if (to >= from && currentLevel > 1) {
      final traveledPath = buildPath(from, to);
      canvas.drawPath(
        traveledPath,
        Paint()
          ..color = theme.traveledColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = MapConfig.pathWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..isAntiAlias = true,
      );
      _drawDashed(
        canvas,
        traveledPath,
        Paint()
          ..color = Color.lerp(theme.traveledColor, kMapCream, 0.55)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = MapConfig.pathInnerWidth
          ..strokeCap = StrokeCap.round
          ..isAntiAlias = true,
      );
    }
    canvas.restore();
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + MapConfig.pathDash).clamp(0.0, metric.length);
        final tangent = metric.getTangentForOffset(distance);
        if (tangent != null) {
          final sub = metric.extractPath(distance, end);
          canvas.drawPath(sub, paint);
        }
        distance += MapConfig.pathDash + MapConfig.pathGap;
      }
    }
  }

  @override
  bool shouldRepaint(MapPathPainter old) =>
      old.chunkIndex != chunkIndex ||
      old.width != width ||
      old.currentLevel != currentLevel ||
      old.theme.section != theme.section ||
      old.theme.pathColor != theme.pathColor;
}
