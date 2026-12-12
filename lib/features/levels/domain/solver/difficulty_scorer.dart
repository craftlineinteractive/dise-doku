import '../../../game/domain/domain.dart';

/// Turns what a level looks like into one easy-to-read number from 0 to 100.
///
/// The game is casual, so every level stays at or under [easyCeiling] up to
/// level 2000. The score is only for the level lab and the tests; nothing in
/// the game reads it.
abstract final class DifficultyScorer {
  /// No level above this is relaxed enough to ship.
  static const int easyCeiling = 35;

  /// Where the accepted solver search ends. A small search means the player
  /// can see the next move instead of guessing.
  static const int earlyNodes = 150;
  static const int laterNodes = 800;

  static int score({
    required LevelDefinition level,
    required int solverNodes,
    required int solutionCount,
  }) {
    final placements = level.solution.length;
    final cells = level.playablePositions.length;
    final hidden = level.clues.where((clue) => clue.isHidden).length;
    final longestSide = level.rows > level.cols ? level.rows : level.cols;

    // Placements matter most: a peak adds one and stands out from the four
    // levels before it.
    final parPart = placements * 5;
    final cellPart = (cells * 0.5).round();
    final nodePart = (solverNodes / 60).clamp(0, 1).round();
    final hiddenPart = hidden > 0 ? 1 : 0;
    final sizePart = (longestSide - 3).clamp(0, 1);

    final total = parPart + cellPart + nodePart + hiddenPart + sizePart;
    return total.clamp(0, easyCeiling);
  }

  /// True when the search stayed small enough for a first-try win.
  static bool isEasySearch(int solverNodes, int levelNumber) => solverNodes <=
      (levelNumber <= 30 ? earlyNodes : laterNodes);
}
