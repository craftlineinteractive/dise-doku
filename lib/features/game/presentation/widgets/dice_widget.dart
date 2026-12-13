import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_shadows.dart';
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
class DiceWidget extends StatelessWidget {
  const DiceWidget({
    super.key,
    required this.value,
    required this.size,
    this.kind = DieKind.normal,
    this.dragging = false,
    this.lifted = false,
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
  final bool dragging;

  /// The player picked this die up (from the tray or the board): it grows a
  /// little and casts a shadow, so the pick is visible without a tint.
  final bool lifted;

  final int landTrigger;
  final int shakeTrigger;
  final int poofTrigger;
  final bool wiggle;

  /// Draw the die alone, exactly [size] square, with no box or shadow: a die
  /// on the board fills its cell and never peeks into the gap.
  final bool tight;

  final String? semanticLabel;

  String _defaultLabel(AppLocalizations l10n) => switch (kind) {
    DieKind.locked => l10n.dieLocked(value),
    DieKind.decoy => l10n.dieDecoy(value),
    DieKind.ghost => l10n.dieUsedUp(value),
    DieKind.normal => l10n.dieNormal(value),
  };

  @override
  Widget build(BuildContext context) {
    Widget die = RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            BoardMetrics.dieRadius(size),
          ),
          // A resting die keeps a soft contact shadow; a held one floats.
          boxShadow: dragging
              ? AppShadows.drag
              : lifted
              ? AppShadows.lifted
              : tight
              ? null
              : AppShadows.die,
        ),
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: DiePainter(value: value, kind: kind, dragging: dragging),
          ),
        ),
      ),
    );

    if (kind == DieKind.locked || kind == DieKind.decoy) {
      die = Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          die,
          Positioned(
            top: -size * 0.06,
            right: -size * 0.06,
            child: SizedBox.square(
              dimension:
                  size *
                  (kind == DieKind.locked
                      ? BoardMetrics.lockBadgeRatio
                      : BoardMetrics.decoyMarkerRatio),
              child: CustomPaint(
                painter: kind == DieKind.locked
                    ? const LockBadgePainter()
                    : const DecoyMarkerPainter(),
              ),
            ),
          ),
        ],
      );
    }

    if (dragging) {
      die = Transform.rotate(
        angle: BoardMetrics.dragTiltRadians,
        child: Transform.scale(scale: BoardMetrics.dragLiftRatio, child: die),
      );
    } else if (lifted) {
      die = Transform.scale(scale: BoardMetrics.liftedScale, child: die);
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
