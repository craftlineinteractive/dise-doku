import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_durations.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../models/clue_visual.dart';
import '../painters/board_metrics.dart';
import '../painters/cell_painter.dart' show clueSideLabel;
import '../painters/clue_style.dart';
import '../painters/dice_fx_painter.dart';
import '../painters/line_colors.dart';

import '../../../../core/theme/line_color_palette.dart';

export 'animated_clue_tile.dart' show AnimatedClueTile;

part 'clue_tile_parts.dart';

/// A flat clue square that sits beside a row or column.
///
/// The tile always wears the colour of its own line, so a row or a column is
/// easy to follow on the board. Status rides on the badge: a check for a
/// matched line, a cross (plus a shake) for a line past its target. A hidden
/// tile is grey, with a dot of its line colour. Nothing depends on colour
/// alone: the number gives the target.
class ClueTile extends StatelessWidget {
  const ClueTile({
    super.key,
    required this.target,
    required this.current,
    required this.state,
    required this.size,
    this.side,
    this.lineIndex,
    this.style,
    this.badgeScale = 1,
    this.sparkle = 1,
    this.flip = 0,
    this.shake = 0,
  });

  final int target;
  final int current;
  final ClueState state;
  final double size;
  final ClueSide? side;
  final int? lineIndex;

  /// Overrides the state colours during a cross-fade.
  final ClueStyle? style;

  /// 0..1 pop on the corner badge.
  final double badgeScale;

  /// 0..1 sparkle animation; 1 means "finished, draw nothing".
  final double sparkle;

  /// 0..1 half-turn used to reveal a hidden tile.
  final double flip;

  /// 0..1 one-shot wiggle after the line went past its target.
  final double shake;

  LineColorTone get _tone => side == null || lineIndex == null
      ? LineColors.row(0)
      : LineColors.forClue(side!, lineIndex!);

  ClueStyle get _style => style ?? clueStyleFor(state, _tone);

  String get _semanticsLabel {
    final where = side == null || lineIndex == null
        ? ''
        : '${clueSideLabel(side!)} ${lineIndex! + 1}, ';

    final stateText = switch (state) {
      ClueState.matched => 'matched',
      ClueState.mismatch => current > target ? 'over target' : 'under target',
      ClueState.hidden => 'hidden',
      ClueState.pending => 'not matched',
    };
    final currentText = state == ClueState.hidden ? '' : ', current $current';
    return '${where}target $target$currentText, $stateText';
  }

  @override
  Widget build(BuildContext context) {
    final s = size;
    final style = _style;
    final radius = BorderRadius.circular(BoardMetrics.clueRadius(s));

    Widget content = style.isHidden
        ? _HiddenFace(size: s, color: style.textColor, dot: style.dot)
        : _ClueNumbers(
            target: target,
            current: current,
            size: s,
            style: style,
          );

    // Mirror the face when the flip has passed halfway, so numbers read right.
    if (flip > 0.5) {
      content = Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationY(math.pi),
        child: content,
      );
    }

    Widget tile = SizedBox.square(
      dimension: s,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(color: style.fill, borderRadius: radius),
              child: Center(child: content),
            ),
          ),
          if (sparkle < 1)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: SparklePainter(sparkle)),
              ),
            ),
          if (style.badge == ClueBadge.check && badgeScale > 0)
            Positioned(
              top: -s * 0.07,
              right: -s * 0.07,
              child: Transform.scale(
                scale: badgeScale,
                child: SizedBox.square(
                  dimension: s * BoardMetrics.clueBadgeRatio,
                  child: CustomPaint(painter: ClueBadgePainter(style.badge, 1)),
                ),
              ),
            ),
          if (style.badge == ClueBadge.cross)
            Positioned(
              top: -s * 0.07,
              right: -s * 0.07,
              child: SizedBox.square(
                dimension: s * BoardMetrics.clueBadgeRatio,
                child: CustomPaint(painter: ClueBadgePainter(style.badge, 1)),
              ),
            ),
        ],
      ),
    );

    if (flip > 0) {
      tile = Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0014)
          ..rotateY(flip * math.pi),
        child: tile,
      );
    }

    if (shake > 0) {
      final dx = math.sin(shake * math.pi * 6) * (1 - shake) * s * 0.05;
      tile = Transform.translate(offset: Offset(dx, 0), child: tile);
    }

    return Semantics(
      label: _semanticsLabel,
      child: ExcludeSemantics(child: tile),
    );
  }
}
