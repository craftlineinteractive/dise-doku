import 'section_mix.dart';

/// The numbers of one tier: board box, placements, palette and extras.
///
/// These are the final values tuned inside the limits of the plan; the tests
/// check every level against them.
class TierSpec {
  const TierSpec({
    required this.tier,
    required this.minRows,
    required this.maxRows,
    required this.minCols,
    required this.maxCols,
    required this.minPar,
    required this.maxPar,
    required this.minValues,
    required this.maxValues,
    required this.maxPaletteValues,
    required this.maxFace,
    required this.valueWeights,
    required this.lockedChance,
    required this.maxLocked,
    required this.decoyChance,
    required this.maxDecoyStacks,
    required this.hiddenChance,
    required this.nodeCap,
    required this.maxSolutions,
  });

  final GameTier tier;
  final int minRows;
  final int maxRows;
  final int minCols;
  final int maxCols;
  final int minPar;
  final int maxPar;

  /// Distinct faces in the tray, decoy stacks included.
  final int minValues;
  final int maxValues;

  /// Distinct faces in a solution.
  final int maxPaletteValues;
  final int maxFace;

  /// Weight of each face, index 0 is face 1. Zero forbids the face.
  final List<int> valueWeights;

  /// Share of levels that start with locked dice, and how many.
  final double lockedChance;
  final int maxLocked;

  /// Share of levels with a decoy stack, and how many stacks a level may hold.
  final double decoyChance;
  final int maxDecoyStacks;

  /// Share of levels with one hidden clue.
  final double hiddenChance;

  /// The most solver nodes a level of this tier may use.
  final int nodeCap;

  /// The most solutions the solver may find before the board feels random.
  final int maxSolutions;

  /// The tier numbers for one level, tuned by the level number.
  static TierSpec forLevel(GameTier tier, int levelNumber) {
    switch (tier) {
      case GameTier.easy:
        final early = levelNumber <= 29;
        return TierSpec(
          tier: tier,
          minRows: 3,
          maxRows: early ? 3 : 4,
          minCols: 3,
          maxCols: early ? 4 : 4,
          minPar: levelNumber <= 10 ? 1 : 2,
          maxPar: levelNumber <= 10 ? 3 : 4,
          minValues: 2,
          maxValues: 3,
          maxPaletteValues: 3,
          maxFace: 4,
          valueWeights: const [6, 6, 5, 2, 0, 0],
          lockedChance: 0.3,
          maxLocked: 3,
          decoyChance: levelNumber <= 10 ? 0 : 0.15,
          maxDecoyStacks: 1,
          hiddenChance: levelNumber < 16 ? 0 : 0.10,
          nodeCap: 150,
          maxSolutions: 12,
        );
      case GameTier.medium:
        return TierSpec(
          tier: tier,
          minRows: 4,
          maxRows: 4,
          minCols: 4,
          maxCols: 5,
          minPar: 4,
          maxPar: 6,
          minValues: 3,
          maxValues: 3,
          maxPaletteValues: 3,
          maxFace: 5,
          valueWeights: const [5, 5, 5, 3, 2, 0],
          lockedChance: 0,
          maxLocked: 0,
          decoyChance: 0.35,
          maxDecoyStacks: 1,
          hiddenChance: levelNumber < 16 ? 0 : 0.20,
          nodeCap: 600,
          maxSolutions: 12,
        );
      case GameTier.hard:
        return TierSpec(
          tier: tier,
          minRows: 4,
          maxRows: 5,
          minCols: 4,
          maxCols: 5,
          minPar: 5,
          maxPar: 7,
          minValues: 3,
          maxValues: 4,
          maxPaletteValues: 4,
          maxFace: 6,
          valueWeights: const [4, 4, 4, 3, 3, 2],
          lockedChance: 0,
          maxLocked: 0,
          decoyChance: 0.55,
          maxDecoyStacks: 1,
          hiddenChance: levelNumber < 16 ? 0 : 0.30,
          nodeCap: 1500,
          maxSolutions: 12,
        );
    }
  }

  /// The move limit of a level of this tier.
  int? moveLimitFor(int par, int levelNumber) {
    if (levelNumber <= 10) return null;
    final limit = switch (tier) {
      GameTier.easy => (par * 2.2).ceil() + 4,
      GameTier.medium => (par * 2).ceil() + 3,
      GameTier.hard => (par * 1.7).ceil() + 3,
    };
    return limit < 1 ? 1 : limit;
  }
}
