import 'package:equatable/equatable.dart';

/// Which part of the curve a level sits on. The game is casual, so no tier is
/// hard; the tiers only describe how many dice and ideas a level uses.
enum LevelTier {
  /// Levels 1 to 3: a 2x2 board, 3 to 4 dice, most of them given.
  early,

  /// Levels 4 to 10: 2x3 boards, 4 to 6 dice.
  simple,

  /// Levels 11 to 20: 3x3 to 3x4 boards, 6 to 8 dice, the first hidden clue
  /// and the first decoy.
  growing,

  /// Level 21 and up: the plateau. 7 to 10 dice, always easy.
  plateau,
}

/// The shape of one level: board box, how many dice, how many are givens, and
/// how many hidden clues and decoys the generator may add.
///
/// The generator fills a box of [rows] x [cols] with exactly [dice] cells, so
/// `rows * cols - dice` cells are holes. The curve picks the box so that holes
/// stay at or below a quarter of the box.
class LevelParams extends Equatable {
  const LevelParams._({
    required this.levelNumber,
    required this.tier,
    required this.rows,
    required this.cols,
    required this.dice,
    required this.locked,
    required this.hiddenClues,
    required this.decoys,
    required this.valueWeights,
    required this.par,
    required this.moveLimit,
  });

  final int levelNumber;
  final LevelTier tier;
  final int rows;
  final int cols;

  /// Dice in the solution, givens included.
  final int dice;

  /// How many of [dice] start on the board as locked givens.
  final int locked;

  /// At most one hidden clue, and only on some levels.
  final int hiddenClues;

  /// Decoy dice in the tray. A decoy is never needed for the solution.
  final int decoys;

  /// Weight of each die face, index 0 is the face 1. A weight of 0 forbids it.
  final List<int> valueWeights;

  /// Dice the player has to place.
  final int par;

  final int moveLimit;

  int get holes => rows * cols - dice;

  double get lockedRatio => dice == 0 ? 0 : locked / dice;

  /// The highest face the level may use.
  int get maxValue => valueWeights.lastIndexWhere((weight) => weight > 0) + 1;

  /// A simpler version of these params, for the generator's last attempts:
  /// one die fewer, no decoys, no hidden clues.
  LevelParams relaxed() => DifficultyCurve.relax(this);

  @override
  List<Object?> get props => [
    levelNumber,
    tier,
    rows,
    cols,
    dice,
    locked,
    hiddenClues,
    decoys,
    valueWeights,
    par,
    moveLimit,
  ];

  @override
  String toString() =>
      'level $levelNumber (${tier.name}) ${rows}x$cols, '
      'dice $dice, locked $locked, par $par, moves $moveLimit, '
      'hidden $hiddenClues, decoys $decoys';
}

/// The easy, slow, plateauing difficulty curve. Pure and deterministic: the
/// same level number always gives the same [LevelParams].
abstract final class DifficultyCurve {
  /// The dice faces a casual player sees: small numbers first.
  static const List<int> easyWeights = [4, 4, 3, 2, 1, 0];
  static const List<int> growingWeights = [4, 4, 3, 3, 2, 1];
  static const List<int> plateauWeights = [5, 5, 4, 4, 2, 1];

  static LevelParams paramsFor(int levelNumber) {
    final n = levelNumber < 1 ? 1 : levelNumber;
    if (n <= 3) return _early(n);
    if (n <= 10) return _simple(n);
    if (n <= 20) return _growing(n);
    return _plateau(n);
  }

  // Levels 1 to 3: 3 or 4 dice, at least 60% of them given, one idea at a time.
  static LevelParams _early(int n) {
    final dice = n <= 2 ? 3 : 4;
    final locked = n <= 2 ? 2 : 3;
    return _paramsFor(
      levelNumber: n,
      tier: LevelTier.early,
      dice: dice,
      locked: locked,
      hiddenClues: 0,
      decoys: 0,
      valueWeights: easyWeights,
    );
  }

  // Levels 4 to 10: 4 to 6 dice, 40 to 50% given, still no decoys.
  static LevelParams _simple(int n) {
    final dice = _clamp(4 + (n - 4) ~/ 2, 4, 6);
    final locked = switch (dice) { 4 => 2, 5 => 2, _ => 3 };
    return _paramsFor(
      levelNumber: n,
      tier: LevelTier.simple,
      dice: dice,
      locked: locked,
      hiddenClues: 0,
      decoys: 0,
      valueWeights: easyWeights,
    );
  }

  // Levels 11 to 20: 6 to 8 dice, 30 to 40% given, then the first hidden clue
  // and the first decoy, one at a time.
  static LevelParams _growing(int n) {
    final dice = _clamp(6 + (n - 11) ~/ 3, 6, 8);
    final locked = switch (dice) { 6 => 2, 7 => 2, _ => 3 };
    return _paramsFor(
      levelNumber: n,
      tier: LevelTier.growing,
      dice: dice,
      locked: locked,
      hiddenClues: n >= 13 && n % 3 == 0 ? 1 : 0,
      decoys: n >= 15 && n % 4 == 0 ? 1 : 0,
      valueWeights: growingWeights,
    );
  }

  // Level 21 and up: the plateau. A four level wave: easy, easier, easy, a
  // touch harder. Never harder than that.
  static LevelParams _plateau(int n) {
    final dice = switch ((n - 21) % 4) { 0 => 8, 1 => 7, 2 => 8, _ => 10 };
    final locked = dice <= 8 ? 2 : 3;
    return _paramsFor(
      levelNumber: n,
      tier: LevelTier.plateau,
      dice: dice,
      locked: locked,
      hiddenClues: n % 3 == 0 ? 1 : 0,
      decoys: n % 4 == 0 ? (n % 8 == 0 ? 2 : 1) : 0,
      valueWeights: plateauWeights,
    );
  }

  /// Drops a die, the decoys and the hidden clues from [params].
  static LevelParams relax(LevelParams params) {
    final fewer = params.dice > 3 ? params.dice - 1 : params.dice;
    final keepLocked = params.locked < fewer ? params.locked : fewer - 1;
    return _paramsFor(
      levelNumber: params.levelNumber,
      tier: params.tier,
      dice: fewer,
      locked: keepLocked < 0 ? 0 : keepLocked,
      hiddenClues: 0,
      decoys: 0,
      valueWeights: params.valueWeights,
    );
  }

  static LevelParams _paramsFor({
    required int levelNumber,
    required LevelTier tier,
    required int dice,
    required int locked,
    required int hiddenClues,
    required int decoys,
    required List<int> valueWeights,
  }) {
    final (rows, cols) = _boxFor(dice, _maxRows(tier), _maxCols(tier));
    final par = dice - locked;
    return LevelParams._(
      levelNumber: levelNumber,
      tier: tier,
      rows: rows,
      cols: cols,
      dice: dice,
      locked: locked,
      hiddenClues: hiddenClues,
      decoys: decoys,
      valueWeights: valueWeights,
      par: par,
      moveLimit: _moveLimit(par, levelNumber),
    );
  }

  /// A generous budget: the player should almost never lose on moves.
  static int _moveLimit(int par, int levelNumber) {
    final safePar = par < 0 ? 0 : par;
    final limit = levelNumber <= 20
        ? (safePar * 2.0).ceil() + 4
        : (safePar * 1.7).ceil() + 3;
    return limit < 1 ? 1 : limit;
  }

  static int _maxRows(LevelTier tier) => switch (tier) {
    LevelTier.early => 3,
    LevelTier.simple => 4,
    LevelTier.growing => 4,
    LevelTier.plateau => 5,
  };

  static int _maxCols(LevelTier tier) => switch (tier) {
    LevelTier.early => 3,
    LevelTier.simple => 4,
    LevelTier.growing => 5,
    LevelTier.plateau => 5,
  };

  /// The most square box that fits [dice] dice with at most a quarter of the
  /// cells left empty. A square board reads better than a long strip.
  static (int, int) _boxFor(int dice, int maxRows, int maxCols) {
    (int, int)? best;
    var bestShort = 0;
    var bestArea = 1 << 30;
    for (var rows = 2; rows <= maxRows; rows++) {
      for (var cols = 2; cols <= maxCols; cols++) {
        final area = rows * cols;
        if (area < dice) continue;
        if (area - dice > (area / 4).ceil()) continue;
        final short = rows < cols ? rows : cols;
        final better = short > bestShort ||
            (short == bestShort && area < bestArea) ||
            (short == bestShort && area == bestArea && rows <= cols);
        if (best == null || better) {
          best = (rows, cols);
          bestShort = short;
          bestArea = area;
        }
      }
    }
    if (best != null) return best;
    return dice <= 4 ? (2, 2) : (dice <= 6 ? (2, 3) : (3, 3));
  }

  static int _clamp(int value, int low, int high) =>
      value < low ? low : (value > high ? high : value);
}
