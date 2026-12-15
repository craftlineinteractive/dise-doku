import '../../profile/domain/booster_kind.dart';

/// The one place that says at which level each booster unlocks.
///
/// This is presentation only: the engine and the rules do not know about it,
/// and the counts still come from the player economy.
abstract final class BoosterUnlockConfig {
  static const Map<BoosterKind, int> _levels = {
    BoosterKind.hint: 1,
    BoosterKind.undo: 1,
    BoosterKind.clearDecoys: 12,
    BoosterKind.reveal: 16,
  };

  /// The first level that unlocks [kind].
  static int levelFor(BoosterKind kind) => _levels[kind]!;

  /// True while the player has not reached the unlock level.
  static bool isLocked(BoosterKind kind, int currentLevel) =>
      currentLevel < levelFor(kind);

  /// The label of the lock badge, for example "Lv12".
  static String badgeLabel(BoosterKind kind) => 'Lv${levelFor(kind)}';
}
