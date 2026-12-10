import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_durations.dart';
import '../../../../core/theme/app_game_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared_widgets/indicators/count_badge.dart';
import '../../../../shared_widgets/panels/game_panel.dart';
import '../models/tray_visual.dart';
import '../painters/board_metrics.dart';
import 'dice_widget.dart';

/// Inset tray of available dice.
///
/// Slots wrap onto a second row when six do not fit, so a narrow phone keeps
/// every die reachable.
class DiceTray extends StatelessWidget {
  const DiceTray({
    super.key,
    required this.tray,
    required this.slotSize,
    this.selectedIndex,
    this.onSlotSelected,
  });

  final TrayVisual tray;
  final double slotSize;
  final int? selectedIndex;
  final ValueChanged<int>? onSlotSelected;

  @override
  Widget build(BuildContext context) {
    final gap = slotSize * 0.24;

    return GamePanel(
      variant: GamePanelVariant.inset,
      radius: AppRadii.tray,
      padding: EdgeInsets.symmetric(
        horizontal: slotSize * 0.3,
        vertical: slotSize * 0.26,
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: gap,
        runSpacing: gap * 0.6,
        children: [
          for (var i = 0; i < tray.slots.length; i++)
            TraySlot(
              key: ValueKey<String>('tray-slot-$i'),
              slot: tray.slots[i],
              size: slotSize,
              selected: selectedIndex == i,
              onTap: onSlotSelected == null ? null : () => onSlotSelected!(i),
            ),
        ],
      ),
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

  String get _semanticsLabel => slot.isUsedUp
      ? 'Die ${slot.value}, none left'
      : 'Die ${slot.value}, ${slot.count} left';

  @override
  Widget build(BuildContext context) {
    final box = size * BoardMetrics.traySlotRatio;

    Widget die = DiceWidget(value: slot.value, size: size, kind: slot.die.kind);

    if (selected) {
      die = Container(
        decoration: BoxDecoration(
          borderRadius: AppRadii.iconButtonAll,
          boxShadow: [
            BoxShadow(
              color: GameColors.trayGlow.withValues(alpha: 0.75),
              blurRadius: size * 0.35,
              spreadRadius: size * 0.04,
            ),
          ],
        ),
        child: die,
      );
    }

    return Semantics(
      label: _semanticsLabel,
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
                AnimatedSlide(
                  duration: AppDurations.fast,
                  offset: Offset(0, selected ? -0.08 : 0),
                  child: die,
                ),
                if (!slot.isUsedUp)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CountBadge(
                      count: slot.count,
                      tone: CountBadgeTone.dark,
                      minSize: size * BoardMetrics.trayBadgeRatio,
                    ),
                  ),
                if (selected)
                  Positioned(
                    left: AppSpacing.xs,
                    top: AppSpacing.xs,
                    child: SizedBox.square(
                      dimension: size * 0.16,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          shape: BoxShape.circle,
                        ),
                      ),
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
