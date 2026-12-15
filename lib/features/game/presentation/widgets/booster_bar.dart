import 'package:flutter/widgets.dart';

import '../../../../shared_widgets/buttons/booster_button.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/locale_override.dart';
import '../../../profile/domain/booster_kind.dart';
import '../../../levels/domain/section_features.dart';
import '../../application/booster_unlock_config.dart';

/// The four in-game boosters, always in one evenly spaced row.
///
/// A booster the player has not unlocked yet keeps its place, shows a "Lv12"
/// style badge and a dimmed label, and fires [onLocked] with the unlock level
/// so the screen can explain it. The lock is presentation only.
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
    this.onLocked,
    this.buttonSize = 54,
    this.allowEmptyTaps = false,
    this.level = 1,
    this.freeHint = false,
    this.freeClearDecoys = false,
    this.clearDecoysKey,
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

  /// Called with the unlock level when a locked booster is tapped.
  final ValueChanged<int>? onLocked;

  final double buttonSize;
  final bool allowEmptyTaps;

  /// The level the player is on; decides which boosters are locked.
  final int level;

  /// True while the free first hint of the level is still unused.
  final bool freeHint;

  /// True while the free first Clear Decoys of the level is still unused.
  final bool freeClearDecoys;

  /// Marks the Clear Decoys button for the level 12 tutorial spotlight.
  final Key? clearDecoysKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _booster(
            l10n: l10n,
            kind: BoosterKind.hint,
            icon: AppIconType.hintBulb,
            label: l10n.boosterHint,
            count: hints,
            free: freeHint,
            onPressed: onHint,
          ),
          _booster(
            l10n: l10n,
            kind: BoosterKind.undo,
            icon: AppIconType.undo,
            label: l10n.boosterUndo,
            count: undos,
            onPressed: onUndo,
          ),
          _booster(
            l10n: l10n,
            kind: BoosterKind.clearDecoys,
            icon: AppIconType.trash,
            label: l10n.boosterClearDecoys,
            count: clearDecoys,
            free: freeClearDecoys,
            buttonKey: clearDecoysKey,
            onPressed: onClearDecoys,
          ),
          _booster(
            l10n: l10n,
            kind: BoosterKind.reveal,
            icon: AppIconType.eye,
            label: l10n.boosterReveal,
            count: reveals,
            onPressed: onReveal,
          ),
        ],
      ),
    );
  }

  Widget _booster({
    required AppLocalizations l10n,
    required BoosterKind kind,
    required AppIconType icon,
    required String label,
    required int count,
    required VoidCallback? onPressed,
    bool free = false,
    Key? buttonKey,
  }) {
    final locked = BoosterUnlockConfig.isLocked(kind, level);
    // Only the two boosters with a section feature get the NEW capsule, on
    // the unlock level and the next two.
    final featureId = switch (kind) {
      BoosterKind.clearDecoys => 'clearDecoys',
      BoosterKind.reveal => 'reveal',
      _ => null,
    };
    final showNew = featureId != null &&
        SectionFeatureConfig.newAt(level).any((f) => f.id == featureId);

    return BoosterButton(
      key: buttonKey,
      icon: icon,
      label: label,
      count: count,
      size: buttonSize,
      allowEmpty: allowEmptyTaps,
      freeUse: free && !locked,
      showNew: showNew && !locked,
      lockLabel: locked
          ? l10n.boosterLockBadge(BoosterUnlockConfig.levelFor(kind))
          : null,
      onLockedTap: () => onLocked?.call(BoosterUnlockConfig.levelFor(kind)),
      onPressed: allowEmptyTaps || count > 0 ? (onPressed ?? () {}) : null,
    );
  }
}
