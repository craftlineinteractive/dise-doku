/// A repository that can prepare levels before they are asked for.
abstract interface class LevelPrewarmer {
  /// Starts building the next levels in the background.
  void prewarmFrom(int levelNumber, {int count});
}
