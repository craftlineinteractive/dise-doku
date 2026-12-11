import '../../../game/domain/domain.dart';

/// Turns what a level looks like into one easy-to-read number.
///
/// The game is casual, so every level stays below [easyCeiling]. The score is
/// only for the level lab and the tests; nothing in the game reads it.
abstract final class DifficultyScorer {
  /// No level above this is relaxed enough to ship.
  static const int easyCeiling = 45;

  /// Where the accepted solver search ends: more nodes means more guesswork.
  static const int easyNodes = 200;
  static const int plateauNodes = 2000;

  static int score({
    required LevelDefinition level,
    required int solverNodes,
    required int solutionCount,
  }) {
    final dice = level.emptyPositions.length + level.lockedDice.length;
    final lockedRatio = dice == 0 ? 0.0 : level.lockedDice.length / dice;
    final hidden = level.clues.where((clue) => clue.isHidden).length;
    final decoys = level.tray
        .where((stack) => stack.isDecoy)
        .fold(0, (sum, stack) => sum + stack.count);
    final longestSide = level.rows > level.cols ? level.rows : level.cols;

    final dicePart = (dice - 3).clamp(0, 7) * 2;
    final lockedPart = ((1 - lockedRatio) * 10).round().clamp(0, 10);
    final searchPart = (solverNodes / 40).clamp(0, 8).round();
    final hiddenPart = hidden > 0 ? 4 : 0;
    final decoyPart = decoys.clamp(0, 2) * 2;
    final sizePart = (longestSide - 3).clamp(0, 3);

    final total =
        dicePart +
        lockedPart +
        searchPart +
        hiddenPart +
        decoyPart +
        sizePart;
    return total.clamp(0, 100);
  }

  /// True when the search stayed small enough for a first-try win.
  static bool isEasySearch(int solverNodes, int levelNumber) =>
      solverNodes <= (levelNumber <= 20 ? easyNodes : plateauNodes);
}
