import 'package:flutter/widgets.dart';

import '../../../../shared_widgets/buttons/booster_button.dart';
import '../../../../shared_widgets/icons/app_icon.dart';

/// The four in-game boosters, evenly spaced and safe-area aware.
class BoosterBar extends StatelessWidget {
  const BoosterBar({
    super.key,
    this.hints = 3,
    this.undos = 2,
    this.clearDecoys = 1,
    this.reveals = 1,
    this.onHint,
    this.onUndo,
    this.onClearDecoys,
    this.onReveal,
    this.buttonSize = 54,
    this.allowEmptyTaps = false,
    this.showClear = true,
  });

  /// When true a booster with 0 left still fires its callback, so the screen
  /// can open the "no boosters left" dialog instead of a dead button.

  final int hints;
  final int undos;
  final int clearDecoys;
  final int reveals;
  final VoidCallback? onHint;
  final VoidCallback? onUndo;
  final VoidCallback? onClearDecoys;
  final VoidCallback? onReveal;
  final double buttonSize;
  final bool allowEmptyTaps;

  /// False on a level with no decoys: a dead Clear button is not shown, and
  /// the other three re-centre.
  final bool showClear;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          BoosterButton(
            icon: AppIconType.hintBulb,
            label: 'Hint',
            count: hints,
            size: buttonSize,
            allowEmpty: allowEmptyTaps,
            onPressed: allowEmptyTaps || hints > 0 ? (onHint ?? () {}) : null,
          ),
          BoosterButton(
            icon: AppIconType.undo,
            label: 'Undo',
            count: undos,
            size: buttonSize,
            allowEmpty: allowEmptyTaps,
            onPressed: allowEmptyTaps || undos > 0 ? (onUndo ?? () {}) : null,
          ),
          if (showClear)
            BoosterButton(
              icon: AppIconType.trash,
              label: 'Clear',
              count: clearDecoys,
              size: buttonSize,
              allowEmpty: allowEmptyTaps,
              onPressed: allowEmptyTaps || clearDecoys > 0
                  ? (onClearDecoys ?? () {})
                  : null,
            ),
          BoosterButton(
            icon: AppIconType.eye,
            label: 'Reveal',
            count: reveals,
            size: buttonSize,
            allowEmpty: allowEmptyTaps,
            onPressed: allowEmptyTaps || reveals > 0
                ? (onReveal ?? () {})
                : null,
          ),
        ],
      ),
    );
  }
}
