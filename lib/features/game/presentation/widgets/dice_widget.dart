import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/locale_override.dart';
import '../models/die_visual.dart';
import '../painters/board_metrics.dart';
import '../painters/die_painter.dart';
import '../painters/dice_fx_painter.dart';
import 'dice_animations.dart';

/// One die drawn entirely in code.
///
/// The face is a [DiePainter]; locked and decoy dice get a corner badge so the
/// state never relies on colour alone. Animations are opt-in: pass a trigger
/// and the matching wrapper plays once when it changes.
///
/// This widget draws a die where it is. A die that the player picks up is
/// wrapped in [LiftedDie], which adds the rise, the scale and the shadow.
class DiceWidget extends StatelessWidget {
  const DiceWidget({
    super.key,
    required this.value,
    required this.size,
    this.kind = DieKind.normal,
    this.dragging = false,
    this.lift = 0,
    this.landTrigger = 0,
    this.shakeTrigger = 0,
    this.poofTrigger = 0,
    this.wiggle = false,
    this.tight = false,
    this.semanticLabel,
  });

  final int value;
  final double size;
  final DieKind kind;

  /// A die under the finger: full lift, thicker side, no animation.
  final bool dragging;

  /// 0..1 lift, so the beige side thickens as the die rises.
  final double lift;

  final int landTrigger;
  final int shakeTrigger;
  final int poofTrigger;
  final bool wiggle;

  /// Draw the die alone, exactly [size] square, with no box: a die on the
  /// board sits inside its well and never peeks into the gap.
  final bool tight;

  final String? semanticLabel;

  String _defaultLabel(AppLocalizations l10n) => switch (kind) {
    DieKind.locked => l10n.dieLocked(value),
    DieKind.decoy => l10n.dieDecoy(value),
    DieKind.ghost => l10n.dieUsedUp(value),
    DieKind.hint => l10n.dieLocked(value),
    DieKind.normal => l10n.dieNormal(value),
  };

  @override
  Widget build(BuildContext context) {
    Widget die = RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: DiePainter(
            value: value,
            kind: kind,
            dragging: dragging,
            lift: lift,
          ),
        ),
      ),
    );

    if (kind == DieKind.locked ||
        kind == DieKind.decoy ||
        kind == DieKind.hint) {
      final ratio = switch (kind) {
        DieKind.locked => BoardMetrics.lockBadgeRatio,
        DieKind.decoy => BoardMetrics.decoyMarkerRatio,
        DieKind.hint => BoardMetrics.hintBadgeRatio,
        _ => BoardMetrics.decoyMarkerRatio,
      };
      final painter = switch (kind) {
        DieKind.locked => const LockBadgePainter() as CustomPainter,
        DieKind.hint => const HintBadgePainter(),
        _ => const DecoyMarkerPainter(),
      };
      die = Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          die,
          Positioned(
            top: -size * 0.06,
            right: -size * 0.06,
            child: SizedBox.square(
              dimension: size * ratio,
              child: CustomPaint(painter: painter),
            ),
          ),
        ],
      );
    }

    die = DicePoof(trigger: poofTrigger, size: size, child: die);
    die = DiceShake(trigger: shakeTrigger, child: die);
    die = DiceLandAnimation(trigger: landTrigger, size: size, child: die);
    die = DiceWiggle(active: wiggle, child: die);

    return Semantics(
      label: semanticLabel ?? _defaultLabel(context.l10n),
      image: true,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: tight ? size : size * BoardMetrics.traySlotRatio,
          child: Center(child: die),
        ),
      ),
    );
  }
}

/// Convenience: the die plus a little breathing room, for rows of dice.
class DiceRow extends StatelessWidget {
  const DiceRow({super.key, required this.dice, required this.size});

  final List<DieVisual> dice;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (var i = 0; i < dice.length; i++)
          DiceWidget(
            key: ValueKey('dice-row-$i'),
            value: dice[i].value,
            size: size,
            kind: dice[i].kind,
          ),
      ],
    );
  }
}
