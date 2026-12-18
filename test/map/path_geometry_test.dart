import 'dart:math' as math;

import 'package:disedoku/features/map/domain/map_config.dart';
import 'package:disedoku/features/map/domain/path_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('map grid round trips', () {
    test('section, index and chunk round trip for every level', () {
      for (var level = 1; level <= MapConfig.totalLevels; level++) {
        final section = PathGeometry.sectionOf(level);
        final index = PathGeometry.indexInSection(level);
        final chunk = PathGeometry.chunkOf(level);
        final inChunk = PathGeometry.indexInChunk(level);
        expect((section - 1) * 100 + index + 1, level);
        expect(chunk, (level - 1) ~/ 10);
        expect(inChunk, (level - 1) % 10);
        final bounds = PathGeometry.chunkBounds(chunk);
        expect(bounds.firstLevel <= level && level <= bounds.lastLevel, isTrue);
        expect(bounds.index, chunk);
        expect(bounds.height, MapConfig.chunkHeight);
      }
    });

    test('section boundaries at 100/101, 1000/1001 and 9999/10000', () {
      expect(PathGeometry.sectionOf(100), 1);
      expect(PathGeometry.sectionOf(101), 2);
      expect(PathGeometry.indexInSection(100), 99);
      expect(PathGeometry.indexInSection(101), 0);
      expect(PathGeometry.sectionOf(1000), 10);
      expect(PathGeometry.sectionOf(1001), 11);
      expect(PathGeometry.sectionOf(9999), 100);
      expect(PathGeometry.sectionOf(10000), 100);
      expect(PathGeometry.sectionStartLevel(2), 101);
      expect(PathGeometry.sectionStartLevel(100), 9901);
    });

    test('chunk bounds cover the whole map without gaps or overlap', () {
      var previousTop = 0.0;
      for (var c = 0; c < MapConfig.chunkCount; c++) {
        final b = PathGeometry.chunkBounds(c);
        expect(b.yBottom, closeTo(previousTop, 1e-9));
        expect(b.yTop, closeTo(b.yBottom + MapConfig.chunkHeight, 1e-9));
        expect(b.firstLevel, c * 10 + 1);
        expect(b.lastLevel, c * 10 + 10);
        previousTop = b.yTop;
      }
      expect(previousTop, MapConfig.totalHeight);
    });
  });

  group('node geometry', () {
    test('deterministic for the same level and width', () {
      for (final level in [1, 2, 7, 100, 101, 250, 5000, 10000]) {
        final a = PathGeometry.nodeCenter(level, 420);
        final b = PathGeometry.nodeCenter(level, 420);
        expect(a, b);
        expect(PathGeometry.nodeX(level, 420), a.dx);
        expect(a.dy, (level - 0.5) * MapConfig.verticalStep);
      }
    });

    test('x stays inside the side margins for every level and width', () {
      for (final width in [320.0, 360.0, 390.0, 420.0, 430.0]) {
        final minX = width * MapConfig.marginRatio;
        final maxX = width * (1 - MapConfig.marginRatio);
        for (var level = 1; level <= MapConfig.totalLevels; level += 7) {
          final x = PathGeometry.nodeX(level, width);
          expect(x, greaterThanOrEqualTo(minX - 1e-9));
          expect(x, lessThanOrEqualTo(maxX + 1e-9));
        }
        expect(PathGeometry.nodeX(1234, width), inInclusiveRange(minX, maxX));
      }
    });

    test('y strictly increases with the level', () {
      var previous = -1.0;
      for (var level = 1; level <= MapConfig.totalLevels; level += 1) {
        final y = PathGeometry.nodeCenter(level, 420).dy;
        expect(y, greaterThan(previous));
        previous = y;
      }
    });

    test('consecutive node distance stays in a smooth band', () {
      for (final width in [360.0, 420.0, 430.0]) {
        for (var level = 1; level < MapConfig.totalLevels; level += 3) {
          final a = PathGeometry.nodeCenter(level, width);
          final b = PathGeometry.nodeCenter(level + 1, width);
          final d = (b - a).distance;
          expect(d, greaterThanOrEqualTo(MapConfig.verticalStep * 0.9));
          expect(d, lessThanOrEqualTo(width * 0.42 + MapConfig.verticalStep));
        }
      }
    });

    test('spline continuity across chunk and section joins', () {
      final width = 420.0;
      for (final level in [10, 100, 1000, 5000, 9990]) {
        // Segment ending at level + 1 ends exactly on its node centre.
        final before = PathGeometry.segmentPoint(level, 1, width);
        final node = PathGeometry.nodeCenter(level + 1, width);
        expect((before - node).distance, lessThan(1e-6));
        // Next segment starts on the same node.
        final after = PathGeometry.segmentPoint(level + 1, 0, width);
        expect((after - node).distance, lessThan(1e-6));
      }
      for (final level in [2, 50, 99, 999, 9998]) {
        final start = PathGeometry.segmentPoint(level, 0, width);
        final end = PathGeometry.segmentPoint(level, 1, width);
        expect(start, PathGeometry.nodeCenter(level, width));
        expect(end, PathGeometry.nodeCenter(level + 1, width));
        final mid = PathGeometry.segmentPoint(level, 0.5, width);
        expect(mid.dy, closeTo((start.dy + end.dy) / 2, 1e-6));
        expect(mid.dx, inInclusiveRange(width * 0.1, width * 0.9));
      }
    });

    test('spline stays close to the chord', () {
      final width = 420.0;
      for (var level = 1; level < MapConfig.totalLevels; level += 37) {
        final p = PathGeometry.splineSegment(level, width);
        final start = p.first;
        final end = p.last;
        for (final t in [0.25, 0.5, 0.75]) {
          final chord = Offset.lerp(start, end, t)!;
          final pt = PathGeometry.segmentPoint(level, t, width);
          expect((pt - chord).distance, lessThan(width * 0.25));
        }
      }
    });
  });

  group('chunk local coordinates and scroll math', () {
    test('every level sits inside its own chunk', () {
      for (final level in [1, 10, 11, 100, 101, 5000, 10000]) {
        final chunk = PathGeometry.chunkOf(level);
        final localY = PathGeometry.chunkLocalY(level);
        expect(localY, greaterThanOrEqualTo(0));
        expect(localY, lessThanOrEqualTo(MapConfig.chunkHeight));
        final expected =
            PathGeometry.chunkBounds(chunk).yTop -
            PathGeometry.nodeCenter(level, 420).dy;
        expect(localY, closeTo(expected, 1e-6));
      }
      expect(PathGeometry.chunkLocalY(1), closeTo(874, 1e-6));
      expect(PathGeometry.chunkLocalY(10), closeTo(46, 1e-6));
    });

    test('initial offset puts the current level at 62 percent', () {
      const height = 700.0;
      final total =
          MapConfig.startCapHeight +
          MapConfig.totalHeight +
          MapConfig.topCapHeight;
      final maxScroll = total - height;
      for (final level in [1, 7, 100, 101, 250, 5000, 10000]) {
        final offset = PathGeometry.scrollOffsetForLevel(
          level,
          viewportHeight: height,
          maxScrollExtent: maxScroll,
        );
        expect(offset, inInclusiveRange(0, maxScroll));
        final y = PathGeometry.screenY(level, height, offset);
        // At the very top the clamp makes level 10000 sit lower than 62%.
        if (level < 10000) {
          expect(y, closeTo(height * 0.62, 1e-6), reason: '$level -> $y');
        } else {
          expect(y, lessThanOrEqualTo(height * 0.62 + 1e-6));
          expect(y, greaterThan(0));
        }
      }
    });

    test('viewport centre section follows a scroll', () {
      const height = 700.0;
      final start = PathGeometry.scrollOffsetForLevel(
        101,
        viewportHeight: height,
        maxScrollExtent: 1e9,
      );
      expect(PathGeometry.sectionAtViewportCenter(start, height), 2);
      final level101Y = PathGeometry.screenY(101, height, start);
      expect(level101Y, closeTo(height * 0.62, 1e-6));
      expect(math.max(0, level101Y), greaterThan(0));
    });
  });
}
