import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../../../../core/theme/app_game_colors.dart';
import '../models/clue_visual.dart';
import '../models/die_visual.dart';
import 'board_metrics.dart';

/// What a board cell should look like right now.
enum CellVisualState { empty, highlighted, invalidHighlight, hint, occupied }

/// Cached well floors: one [ui.Picture] per size and fill colour.
///
/// A well is made of a flat floor and four thin gradient strips, so drawing
/// 25 of them per frame would be wasteful. The picture is recorded once and
/// then drawn by every cell of that size; a new size or fill records a new one.
abstract final class CellWellSprites {
  static final Map<_WellKey, ui.Picture> _cache = {};

  /// Number of recorded wells, for the cache test.
  static int get cachedCount => _cache.length;

  static void clear() {
    for (final picture in _cache.values) {
      picture.dispose();
    }
    _cache.clear();
  }

  static ui.Picture pictureFor({
    required Size size,
    required Color floor,
    double devicePixelRatio = 1,
  }) {
    final key = _WellKey(
      size.width,
      size.height,
      floor.toARGB32(),
      devicePixelRatio,
    );
    final cached = _cache[key];
    if (cached != null) return cached;
    if (_cache.length >= 96) clear();
    final picture = _record(size, floor);
    _cache[key] = picture;
    return picture;
  }

  static ui.Picture _record(Size size, Color floor) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final s = size.shortestSide;
    final rect = Rect.fromLTWH(
      (size.width - s) / 2,
      (size.height - s) / 2,
      s,
      s,
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(BoardMetrics.cellRadius(s)),
    );

    // Floor: a flat grey-blue, darker than the board panel.
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = floor
        ..isAntiAlias = true,
    );

    canvas.save();
    canvas.clipRRect(rrect);

    // Light comes from the top-left: a navy-grey shadow along the top and the
    // left rim. The two strips overlap at the corner and get naturally darker.
    final shadow = s * BoardMetrics.wellShadowRatio;
    final shadowPaint = Paint()..isAntiAlias = true;
    final shadowTop = GameColors.wellShadow.withValues(alpha: 0.28);
    final shadowClear = GameColors.wellShadow.withValues(alpha: 0);

    shadowPaint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [shadowTop, shadowClear],
    ).createShader(Rect.fromLTWH(rect.left, rect.top, s, shadow));
    canvas.drawRect(Rect.fromLTWH(rect.left, rect.top, s, shadow), shadowPaint);

    shadowPaint.shader = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [shadowTop, shadowClear],
    ).createShader(Rect.fromLTWH(rect.left, rect.top, shadow, s));
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.top, shadow, s),
      shadowPaint,
    );

    // A thin white highlight hugs the inside of the bottom and right rim.
    final highlight = s * BoardMetrics.wellHighlightRatio;
    final highlightPaint = Paint()..isAntiAlias = true;
    final lightEdge = GameColors.wellHighlight.withValues(alpha: 0.55);
    final lightClear = GameColors.wellHighlight.withValues(alpha: 0);

    highlightPaint.shader = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [lightEdge, lightClear],
    ).createShader(Rect.fromLTWH(rect.left, rect.bottom - highlight, s, highlight));
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.bottom - highlight, s, highlight),
      highlightPaint,
    );

    highlightPaint.shader = LinearGradient(
      begin: Alignment.centerRight,
      end: Alignment.centerLeft,
      colors: [lightEdge, lightClear],
    ).createShader(Rect.fromLTWH(rect.right - highlight, rect.top, highlight, s));
    canvas.drawRect(
      Rect.fromLTWH(rect.right - highlight, rect.top, highlight, s),
      highlightPaint,
    );

    canvas.restore();
    return recorder.endRecording();
  }
}

class _WellKey {
  const _WellKey(this.width, this.height, this.floor, this.devicePixelRatio);

  final double width;
  final double height;
  final int floor;
  final double devicePixelRatio;

  @override
  bool operator ==(Object other) =>
      other is _WellKey &&
      other.width == width &&
      other.height == height &&
      other.floor == floor &&
      other.devicePixelRatio == devicePixelRatio;

  @override
  int get hashCode => Object.hash(width, height, floor, devicePixelRatio);
}

/// Paints a playable cell as a recessed well: a flat floor, a top-left inner
/// shadow and a bottom-right inner highlight. No stroke, no outline, no outer
/// shadow. State changes only the floor colour.
class CellPainter extends CustomPainter {
  CellPainter({
    required this.state,
    this.pulse = 0,
    this.devicePixelRatio = 1,
  });

  final CellVisualState state;

  /// 0..1 hint pulse, driven by the cell widget.
  final double pulse;

  /// Part of the well cache key, so a different pixel grid records again.
  final double devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final sprite = CellWellSprites.pictureFor(
      size: size,
      floor: _colorFor(),
      devicePixelRatio: devicePixelRatio,
    );
    canvas.drawPicture(sprite);
  }

  Color _colorFor() {
    const base = GameColors.cellFlat;
    return switch (state) {
      CellVisualState.empty || CellVisualState.occupied => base,
      CellVisualState.highlighted => GameColors.wellDropTint,
      CellVisualState.invalidHighlight => GameColors.wellInvalidTint,
      CellVisualState.hint => Color.lerp(
        base,
        GameColors.cellHintGold,
        0.25 + 0.35 * pulse,
      )!,
    };
  }

  @override
  bool shouldRepaint(CellPainter old) =>
      old.state != state ||
      old.pulse != pulse ||
      old.devicePixelRatio != devicePixelRatio;
}

/// Chooses the cell look from its view model flags.
CellVisualState cellStateFor({
  required bool isHole,
  required DieVisual? die,
  required bool isHighlighted,
  required bool isHint,
  required bool invalidHighlight,
}) {
  if (isHole) return CellVisualState.empty;
  if (isHint) return CellVisualState.hint;
  if (invalidHighlight) return CellVisualState.invalidHighlight;
  if (isHighlighted) return CellVisualState.highlighted;
  if (die != null) return CellVisualState.occupied;
  return CellVisualState.empty;
}

/// Eased pulse shared by the cell hint and the hidden clue shimmer.
double pulseWave(double t) => 0.5 + 0.5 * math.sin(t * math.pi * 2);

/// Clue side as the words used by semantics labels.
String clueSideLabel(ClueSide side) => switch (side) {
  ClueSide.top || ClueSide.bottom => 'Column',
  ClueSide.left || ClueSide.right => 'Row',
};
