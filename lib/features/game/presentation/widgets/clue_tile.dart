import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_durations.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/locale_override.dart';
import '../models/clue_visual.dart';
import '../painters/board_metrics.dart';
import '../painters/clue_style.dart';
import '../painters/dice_fx_painter.dart';

export 'animated_clue_tile.dart' show AnimatedClueTile;

part 'clue_tile_parts.dart';

/// A flat clue square that sits beside a row or column.
///
/// Every unmatched line is red, a matched line is green with a check badge and
/// a hidden clue is grey with a "?". Nothing depends on colour alone.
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

  /// 0..1 sparkle animation; 1 means "finished, draw nothing".
  final double sparkle;

  /// 0..1 half-turn used to reveal a hidden tile.
  final double flip;

  ClueStyle get _style => style ?? clueStyleFor(state);

  /// The spoken line: row or column, the numbers and the state, in the
  /// current language.
  String _semanticsLabel(AppLocalizations l10n) {
    final number = (lineIndex ?? 0) + 1;
    final isRow = side == ClueSide.left || side == ClueSide.right;
    switch (state) {
      case ClueState.hidden:
        return isRow ? l10n.clueRowHidden(number) : l10n.clueColumnHidden(number);
      case ClueState.matched:
        return isRow
            ? l10n.clueRowMatched(number, target, current)
            : l10n.clueColumnMatched(number, target, current);
      case ClueState.mismatch:
        if (current > target) {
          return isRow
              ? l10n.clueRowOver(number, target, current)
              : l10n.clueColumnOver(number, target, current);
        }
        return isRow
            ? l10n.clueRowUnder(number, target, current)
            : l10n.clueColumnUnder(number, target, current);
      case ClueState.pending:
        return isRow
            ? l10n.clueRowNotMatched(number, target, current)
            : l10n.clueColumnNotMatched(number, target, current);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = size;
    final style = _style;
    final radius = BorderRadius.circular(BoardMetrics.clueRadius(s));

    Widget content = style.isHidden
        ? _HiddenFace(size: s, color: style.textColor)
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
      label: _semanticsLabel(context.l10n),
      child: ExcludeSemantics(child: tile),
    );
  }
}
