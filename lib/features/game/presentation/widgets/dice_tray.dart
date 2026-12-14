import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_game_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/indicators/count_badge.dart';
import '../models/tray_visual.dart';
import '../painters/board_metrics.dart';
import 'lifted_die.dart';

/// Flat tray of available dice.
///
/// The panel uses the board panel colour and radius, and the game page gives
/// it the same side margins, so both panels line up. Dice sit evenly across
/// the width; when six no longer fit the dice get smaller instead of wrapping.
/// The selected die sits on a flat accent fill, so the pick shows without
/// moving the tray.
class DiceTray extends StatelessWidget {
  const DiceTray({
    super.key,
    required this.tray,
    required this.slotSize,
    this.selectedIndex,
    this.draggingIndex,
    this.onSlotSelected,
    this.onSlotDragStart,
    this.onSlotDragUpdate,
    this.onSlotDragEnd,
  });

  final TrayVisual tray;

  /// Largest die size the tray may use; it shrinks to fit many dice.
  final double slotSize;

  final int? selectedIndex;

  /// The slot whose die is under the finger. It shows an empty well, so the
  /// player sees the die leave the tray.
  final int? draggingIndex;
  final ValueChanged<int>? onSlotSelected;

  /// A pan started on a tray die: the drag layer takes it from here.
  final void Function(int index, Offset global)? onSlotDragStart;
  final void Function(Offset global)? onSlotDragUpdate;
  final VoidCallback? onSlotDragEnd;

  @override
  Widget build(BuildContext context) {
    final count = math.max(tray.slots.length, 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = slotSize * 0.34;
        final available = constraints.maxWidth - padding * 2;
        // Every slot box is 1.18 dice wide; keep a sliver of air between them.
        final size = math.min(slotSize, available / (count * 1.3));
        final die = math.max(size, AppSpacing.minTouchTarget / 1.18);

        return DecoratedBox(
          decoration: const BoxDecoration(
            color: GameColors.boardPanel,
            borderRadius: AppRadii.panelAll,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: padding,
              vertical: slotSize * 0.3,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var i = 0; i < tray.slots.length; i++)
                  TraySlot(
                    key: ValueKey<String>('tray-slot-$i'),
                    slot: tray.slots[i],
                    size: die,
                    selected: selectedIndex == i,
                    hideDie: draggingIndex == i,
                    onTap: onSlotSelected == null
                        ? null
                        : () => onSlotSelected!(i),
                    onDragStart: onSlotDragStart == null
                        ? null
                        : (global) => onSlotDragStart!(i, global),
                    onDragUpdate: onSlotDragUpdate,
                    onDragEnd: onSlotDragEnd,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One tray slot: a die that lifts when selected, plus a count badge that
/// stays on the surface.
class TraySlot extends StatelessWidget {
  const TraySlot({
    super.key,
    required this.slot,
    required this.size,
    this.selected = false,
    this.hideDie = false,
    this.onTap,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
  });

  final TraySlotVisual slot;
  final double size;
  final bool selected;

  /// The die is being carried by the finger, so the slot stays empty.
  final bool hideDie;
  final VoidCallback? onTap;
  final void Function(Offset global)? onDragStart;
  final void Function(Offset global)? onDragUpdate;
  final VoidCallback? onDragEnd;

  String _semanticsLabel(AppLocalizations l10n) {
    if (slot.isUsedUp) return l10n.dieUsedUp(slot.value);
    if (slot.isUnlimited) return l10n.trayDieReusable(slot.value);
    return l10n.trayDieLeft(slot.value, slot.count!);
  }

  @override
  Widget build(BuildContext context) {
    final box = size * BoardMetrics.traySlotRatio;

    return Semantics(
      label: _semanticsLabel(context.l10n),
      button: onTap != null,
      selected: selected,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onPanStart: onDragStart == null
              ? null
              : (details) => onDragStart!(details.globalPosition),
          onPanUpdate: onDragUpdate == null
              ? null
              : (details) => onDragUpdate!(details.globalPosition),
          onPanEnd: onDragEnd == null ? null : (_) => onDragEnd!(),
          child: SizedBox.square(
            dimension: box,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (!hideDie)
                  LiftedDie(
                    value: slot.value,
                    size: size,
                    kind: slot.die.kind,
                    lifted: selected,
                  ),
                if (!slot.isUsedUp && !slot.isUnlimited)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CountBadge(
                      count: slot.count!,
                      tone: CountBadgeTone.dark,
                      minSize: size * BoardMetrics.trayBadgeRatio,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
