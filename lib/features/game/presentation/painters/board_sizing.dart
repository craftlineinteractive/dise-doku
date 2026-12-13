import 'dart:math' as math;

import 'board_metrics.dart';

/// One place that turns the space a board gets into a cell size.
///
/// The size is `available / max(rows + gutter, cols + gutter)`, clamped to the
/// board's smallest and largest cell, then snapped to whole device pixels, so
/// cells, clues and dice never land on a half pixel.
abstract final class BoardSizing {
  /// Square cell size in logical pixels for a board drawn in [width] x [height].
  static double cellFor({
    required double width,
    required double height,
    required int rows,
    required int cols,
    required double devicePixelRatio,
  }) {
    final available =
        math.min(width, height) - 2 * BoardMetrics.boardEdgeInset;
    final units = math.max(
      rows + BoardMetrics.gapRatio * (rows - 1),
      cols + BoardMetrics.gapRatio * (cols - 1),
    );
    final raw = available / units;
    return snap(
      raw.clamp(BoardMetrics.minCellSize, BoardMetrics.maxCellSize),
      devicePixelRatio,
    );
  }

  /// Rounds [value] down to a whole device pixel.
  static double snap(double value, double devicePixelRatio) =>
      (value * devicePixelRatio).floorToDouble() / devicePixelRatio;
}
