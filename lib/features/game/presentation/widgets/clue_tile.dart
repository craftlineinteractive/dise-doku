import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_durations.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/chunky_face.dart';
import '../../../../shared_widgets/typography/outlined_text.dart';
import '../models/clue_visual.dart';
import '../painters/board_metrics.dart';
import '../painters/cell_painter.dart' show clueSideLabel;
import '../painters/clue_style.dart';
import '../painters/dice_fx_painter.dart';

export 'animated_clue_tile.dart' show AnimatedClueTile;

part 'clue_tile_parts.dart';

/// A clue square that sits beside a row or column.
///
/// Pending is navy-grey (untouched), matched is green with a check badge,
/// mismatch is the only red tile and carries a cross, hidden is grey with a
/// "?". Nothing depends on colour alone.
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

  /// 0..1 ring animation; 1 means "finished, draw nothing".
  final double sparkle;

  /// 0..1 half-turn used to reveal a hidden tile.
  final double flip;

  ClueStyle get _style => style ?? clueStyleFor(state);

  String get _semanticsLabel {
    final where = side == null || lineIndex == null
        ? ''
        : '${clueSideLabel(side!)} ${lineIndex! + 1}, ';

    final stateText = switch (state) {
      ClueState.matched => 'matched',
      ClueState.mismatch => 'over target',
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
    final lip = s * BoardMetrics.clueLipRatio;
    final hidden = style.isHidden;

    Widget content = hidden
        ? _HiddenFace(size: s, color: style.textColor)
        : _ClueNumbers(
            target: target,
            current: style.isHidden ? 0 : current,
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

    Widget face = ChunkyFace(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [style.faceTop, style.faceBottom],
      ),
      borderColor: style.lip,
      radius: radius,
      borderWidth: s * 0.035,
      showGloss: !hidden,
      glossInset: s * BoardMetrics.clueGlossInsetRatio,
      glossTop: s * 0.07,
      glossHeight: s * BoardMetrics.clueGlossHeightRatio,
      boxShadow: const [],
      child: Center(child: content),
    );

    Widget tile = SizedBox.square(
      dimension: s,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: lip,
            bottom: 0,
            child: ChunkyLip(color: style.lip, radius: radius),
          ),
          Positioned(left: 0, right: 0, top: 0, bottom: lip, child: face),
          if (sparkle < 1)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: SparkleRingPainter(sparkle)),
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

    return Semantics(
      label: _semanticsLabel,
      child: ExcludeSemantics(child: tile),
    );
  }
}
