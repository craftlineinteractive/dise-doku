/// Game-level sound and haptic events. Widgets and controllers call one
/// method per player action; [AppGameEvents] maps each to one sound and one
/// haptic.
abstract interface class GameEvents {
  void dieLifted();
  void dieDropped();
  void dieReturnedToTray();
  void placeRejected();
  void clueMatched();
  void hintPlaced();
  void undoUsed();
  void clearDecoysUsed();
  void revealUsed();
  void levelFinished(int diceCount);
  void levelLost();
  void heartRefilled();
  void rewardClaimed({required bool includesCoins});
  void coinsEarned();
  void restartOrHomeConfirm();
}

/// Default silent implementation for tests and non-audio hosts.
class NoopGameEvents implements GameEvents {
  const NoopGameEvents();

  @override
  void dieLifted() {}

  @override
  void dieDropped() {}

  @override
  void dieReturnedToTray() {}

  @override
  void placeRejected() {}

  @override
  void clueMatched() {}

  @override
  void hintPlaced() {}

  @override
  void undoUsed() {}

  @override
  void clearDecoysUsed() {}

  @override
  void revealUsed() {}

  @override
  void levelFinished(int diceCount) {}

  @override
  void levelLost() {}

  @override
  void heartRefilled() {}

  @override
  void rewardClaimed({required bool includesCoins}) {}

  @override
  void coinsEarned() {}

  @override
  void restartOrHomeConfirm() {}
}
