import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_durations.dart';
import '../../../../core/theme/app_game_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/indicators/count_badge.dart';
import '../models/tray_visual.dart';
import '../painters/board_metrics.dart';
import 'dice_widget.dart';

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
    this.onSlotSelected,
  });

  final TrayVisual tray;

  /// Largest die size the tray may use; it shrinks to fit many dice.
  final double slotSize;

  final int? selectedIndex;
  final ValueChanged<int>? onSlotSelected;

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
                    onTap: onSlotSelected == null
                        ? null
                        : () => onSlotSelected!(i),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One tray slot: a die, a count badge and a lift when selected.
class TraySlot extends StatelessWidget {
  const TraySlot({
    super.key,
    required this.slot,
    required this.size,
    this.selected = false,
    this.onTap,
  });

  final TraySlotVisual slot;
  final double size;
  final bool selected;
  final VoidCallback? onTap;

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
          child: SizedBox.square(
            dimension: box,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedContainer(
                  duration: AppDurations.fast,
                  decoration: BoxDecoration(
                    borderRadius: AppRadii.iconButtonAll,
                    color: selected
                        ? AppColors.blue.withValues(alpha: 0.2)
                        : AppColors.transparent,
                  ),
                  padding: EdgeInsets.all(size * 0.04),
                  child: DiceWidget(
                    value: slot.value,
                    size: size,
                    kind: slot.die.kind,
                  ),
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
