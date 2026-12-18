import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'map_config.dart';

/// The vertical bounds and level range of one chunk.
class ChunkBounds {
  const ChunkBounds({
    required this.index,
    required this.firstLevel,
    required this.lastLevel,
    required this.yBottom,
    required this.yTop,
  });

  final int index;
  final int firstLevel;
  final int lastLevel;

  /// Distance from the bottom of the whole map, in dp.
  final double yBottom;
  final double yTop;

  double get height => yTop - yBottom;
}

/// Pure, deterministic path and grid math. No Flutter widgets.
abstract final class PathGeometry {
  static int clampLevel(int level) =>
      level.clamp(1, MapConfig.totalLevels);

  /// Section 1..100 for a level 1..10000.
  static int sectionOf(int level) {
    final l = clampLevel(level);
    return (l - 1) ~/ MapConfig.levelsPerSection + 1;
  }

  /// Index 0..99 of a level inside its section.
  static int indexInSection(int level) {
    final l = clampLevel(level);
    return (l - 1) % MapConfig.levelsPerSection;
  }

  /// Chunk 0..999 for a level 1..10000.
  static int chunkOf(int level) {
    final l = clampLevel(level);
    return (l - 1) ~/ MapConfig.levelsPerChunk;
  }

  /// Index 0..9 of a level inside its chunk, counted from the bottom.
  static int indexInChunk(int level) {
    final l = clampLevel(level);
    return (l - 1) % MapConfig.levelsPerChunk;
  }

  static int sectionStartLevel(int section) =>
      (section.clamp(1, MapConfig.sections) - 1) *
          MapConfig.levelsPerSection +
      1;

  static ChunkBounds chunkBounds(int chunkIndex) {
    final c = chunkIndex.clamp(0, MapConfig.chunkCount - 1);
    final first = c * MapConfig.levelsPerChunk + 1;
    final yBottom = c * MapConfig.chunkHeight;
    return ChunkBounds(
      index: c,
      firstLevel: first,
      lastLevel: first + MapConfig.levelsPerChunk - 1,
      yBottom: yBottom,
      yTop: yBottom + MapConfig.chunkHeight,
    );
  }

  /// Horizontal centre for a level, clamped to the side margins.
  static double nodeX(int level, double width) {
    final l = clampLevel(level);
    final section = sectionOf(l);
    final i = indexInSection(l).toDouble();
    final phase = section * MapConfig.phaseStep;
    final wave = MapConfig.waveAmplitude *
        math.sin(i * MapConfig.waveFrequency + phase);
    final variation = MapConfig.waveVariation *
        math.sin(
          i * MapConfig.variationFrequency +
              section * MapConfig.variationPhaseStep,
        );
    final ratio = (0.5 + wave + variation).clamp(
      MapConfig.marginRatio,
      1 - MapConfig.marginRatio,
    );
    return width * ratio;
  }

  /// Centre in map coordinates: x across, y measured up from level 1.
  static Offset nodeCenter(int level, double width) {
    final l = clampLevel(level);
    return Offset(
      nodeX(l, width),
      (l - 0.5) * MapConfig.verticalStep,
    );
  }

  /// Distance from the bottom of the list (start cap included).
  static double contentDistance(int level) =>
      MapConfig.startCapHeight +
      (clampLevel(level) - 0.5) * MapConfig.verticalStep;

  /// Screen y of a level centre in a reverse viewport at [scrollOffset].
  static double screenY(
    int level,
    double viewportHeight,
    double scrollOffset,
  ) =>
      viewportHeight + scrollOffset - contentDistance(level);

  /// Scroll offset that puts [level] at [ratio] of the viewport height.
  static double scrollOffsetForLevel(
    int level, {
    required double viewportHeight,
    required double maxScrollExtent,
    double ratio = MapConfig.viewportTargetRatio,
  }) {
    final offset = contentDistance(level) - viewportHeight * (1 - ratio);
    return offset.clamp(0.0, math.max(0.0, maxScrollExtent));
  }

  /// Chunk local y (from the chunk top) of a level centre.
  static double chunkLocalY(int level) {
    final l = clampLevel(level);
    final bounds = chunkBounds(chunkOf(l));
    return bounds.yTop - (l - 0.5) * MapConfig.verticalStep;
  }

  /// The four cubic Bezier points for the segment level -> level + 1:
  /// start, control 1, control 2, end. The same map coordinate space.
  static List<Offset> splineSegment(int level, double width) {
    final l = clampLevel(level);
    final p0 = nodeCenter(l, width);
    final p1 = nodeCenter(math.min(l + 1, MapConfig.totalLevels), width);
    final before = nodeCenter(math.max(l - 1, 1), width);
    final after = nodeCenter(math.min(l + 2, MapConfig.totalLevels), width);
    final c1 = p0 + (p1 - before) / 6;
    final c2 = p1 - (after - p0) / 6;
    return [p0, c1, c2, p1];
  }

  /// Point on the segment level -> level + 1 at [t] (0..1).
  static Offset segmentPoint(int level, double t, double width) {
    final p = splineSegment(level, width);
    final u = 1 - t;
    final a = u * u * u;
    final b = 3 * u * u * t;
    final c = 3 * u * t * t;
    final d = t * t * t;
    return Offset(
      a * p[0].dx + b * p[1].dx + c * p[2].dx + d * p[3].dx,
      a * p[0].dy + b * p[1].dy + c * p[2].dy + d * p[3].dy,
    );
  }

  /// The visible level range of the map for a scroll offset and viewport.
  static (int, int) visibleLevels(
    double scrollOffset,
    double viewportHeight, {
    int extra = 0,
  }) {
    final lowDistance = scrollOffset - extra;
    final highDistance = scrollOffset + viewportHeight + extra;
    int levelAt(double distance) => ((distance - MapConfig.startCapHeight) /
                MapConfig.verticalStep +
            0.5)
        .round()
        .clamp(1, MapConfig.totalLevels);
    return (levelAt(lowDistance), levelAt(highDistance));
  }

  /// The section at the vertical centre of the viewport.
  static int sectionAtViewportCenter(
    double scrollOffset,
    double viewportHeight,
  ) {
    final (low, high) = visibleLevels(scrollOffset, viewportHeight);
    return sectionOf((low + high) ~/ 2);
  }

  /// Hash used for deterministic decor seeds.
  static int chunkSeed(int section, int chunk, int variant) {
    var h = (MapConfig.decorSeedSalt * 31 + section) & 0x7FFFFFFF;
    h = (h * 31 + chunk) & 0x7FFFFFFF;
    h = (h * 31 + variant) & 0x7FFFFFFF;
    return h == 0 ? 1 : h;
  }
}
