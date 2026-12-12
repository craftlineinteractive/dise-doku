import 'package:equatable/equatable.dart';

/// Which part of the curve a level sits on. The game is casual, so no tier is
/// hard; the tiers only describe how many dice and ideas a level uses.
enum LevelTier {
  /// Levels 1 to 12: one small board, one or two placements, unlimited moves.
  early,

  /// Levels 13 to 40: two to four placements, holes and empty boxes.
  simple,

  /// Levels 41 to 200: the 5x5 board and the first hidden clues.
  growing,

  /// Level 201 and up: the same gentle wave at the ceiling.
  plateau,
}

/// The shape of one level: the board box, how many cells the board has, how
/// many of them start filled, and how many the player must place.
///
/// The board holds [dice] playable cells inside a [rows] x [cols] box, so
/// `rows * cols - dice` cells are holes. [filled] cells hold a die at the
/// start: [locked] givens plus [par] placements. Every other playable cell
/// stays empty (R1).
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

  /// Playable cells, holes left out.
  final int dice;

  /// How many cells hold a die at the start.
  int get filled => locked + par;

  /// How many of [filled] start on the board as locked givens.
  final int locked;

  /// At most one hidden clue, and only from level 31.
  final int hiddenClues;

  /// Decoy dice in the tray. New levels have none (R4).
  final int decoys;

  /// Weight of each die face, index 0 is the face 1. A weight of 0 forbids it.
  final List<int> valueWeights;

  /// The placements the level expects: the fewest dice that finish it.
  final int par;

  /// Null means unlimited moves.
  final int? moveLimit;

  int get holes => rows * cols - dice;

  /// Cells that stay empty at the start.
  int get emptyCells => dice - filled;

  double get lockedRatio => filled == 0 ? 0 : locked / filled;

  double get filledRatio => dice == 0 ? 0 : filled / dice;

  /// The highest face the level may use.
  int get maxValue => valueWeights.lastIndexWhere((weight) => weight > 0) + 1;

  /// True when the player has no move budget.
  bool get isUnlimitedMoves => moveLimit == null;

  /// A simpler version of these params, for the generator's last attempts:
  /// one placement fewer, no hidden clues.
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
      'cells $dice, filled $filled, locked $locked, par $par, '
      'moves ${moveLimit ?? 'any'}, hidden $hiddenClues';
}

/// The easy, slow, sawtooth difficulty curve. Pure and deterministic: the same
/// level number always gives the same [LevelParams].
///
/// Within every group of five levels, levels 1 to 4 are easy and level 5 is a
/// small peak. Every peak is a little harder than the one before it, up to a
/// global ceiling, and the level after a peak drops back down.
abstract final class DifficultyCurve {
  /// The dice faces a casual player sees: small numbers first.
  static const List<int> easyWeights = [5, 5, 4, 3, 0, 0];
  static const List<int> growingWeights = [5, 5, 4, 4, 1, 0];
  static const List<int> plateauWeights = [5, 5, 4, 4, 2, 1];

  /// The most placements any level asks for.
  static const int maxPar = 5;

  static LevelParams paramsFor(int levelNumber) {
    final n = levelNumber < 1 ? 1 : levelNumber;
    final group = (n - 1) ~/ 5;
    final index = (n - 1) % 5;
    final isPeak = index == 4;

    // Level 1 is one short row: an easy welcome.
    if (n == 1) {
      return _paramsFor(
        levelNumber: 1,
        tier: LevelTier.early,
        rows: 1,
        cols: 3,
        cells: 3,
        locked: 1,
        par: 1,
        hiddenClues: 0,
        valueWeights: easyWeights,
      );
    }

    final par = isPeak ? _peakPar(group) : _normalPar(group, index);
    final locked = _lockedFor(par, n);
    final filled = par + locked;
    // Empty boxes are common: only a part of the board holds a die.
    final ratio = n <= 30 ? 0.68 : 0.55;
    final empty = (filled * (1 - ratio) / ratio).ceil();
    final maxSide = n <= 4 ? 3 : (n <= 40 ? 4 : 5);
    final room = maxSide * maxSide;
    var cells = filled + (empty < 1 ? 1 : empty);
    if (cells > room) cells = room;
    if (cells < filled + 1) cells = filled + 1;
    final (rows, cols) = _boxFor(cells, maxSide);

    return _paramsFor(
      levelNumber: n,
      tier: _tierFor(n),
      rows: rows,
      cols: cols,
      cells: cells,
      locked: locked,
      par: par,
      hiddenClues: n >= 31 && n % 4 == 0 ? 1 : 0,
      valueWeights: _weightsFor(n),
    );
  }

  /// The peak of a group: one placement more than the whole group before.
  static int _peakPar(int group) {
    final par = 3 + group;
    return par > maxPar ? maxPar : par;
  }

  /// A normal level of a group. Every value stays below the group's peak.
  static int _normalPar(int group, int index) {
    if (group == 0) return const [1, 2, 2, 2][index];
    if (group == 1) return const [2, 3, 3, 3][index];
    final par = 3 + (index % 2);
    return par > maxPar ? maxPar : par;
  }

  /// Givens are half of the filled cells early, a little fewer later.
  static int _lockedFor(int par, int levelNumber) {
    final ratio = levelNumber <= 30 ? 0.55 : 0.40;
    final locked = (par * ratio / (1 - ratio)).round();
    return locked < 1 ? 1 : locked;
  }

  static LevelTier _tierFor(int n) {
    if (n <= 12) return LevelTier.early;
    if (n <= 40) return LevelTier.simple;
    if (n <= 200) return LevelTier.growing;
    return LevelTier.plateau;
  }

  static List<int> _weightsFor(int n) {
    if (n <= 10) return easyWeights;
    if (n <= 30) return growingWeights;
    return plateauWeights;
  }

  /// Drops the hidden clues and one empty cell from [params]. The par stays:
  /// a peak must keep its extra placement, or the wave would break.
  static LevelParams relax(LevelParams params) {
    final cells = params.dice > params.filled + 1
        ? params.dice - 1
        : params.dice;
    final (rows, cols) = _boxFor(
      cells,
      params.rows > params.cols ? params.rows : params.cols,
    );
    return _paramsFor(
      levelNumber: params.levelNumber,
      tier: params.tier,
      rows: rows,
      cols: cols,
      cells: cells,
      locked: params.locked,
      par: params.par,
      hiddenClues: 0,
      valueWeights: params.valueWeights,
    );
  }

  static LevelParams _paramsFor({
    required int levelNumber,
    required LevelTier tier,
    required int rows,
    required int cols,
    required int cells,
    required int locked,
    required int par,
    required int hiddenClues,
    required List<int> valueWeights,
  }) => LevelParams._(
    levelNumber: levelNumber,
    tier: tier,
    rows: rows,
    cols: cols,
    dice: cells,
    locked: locked,
    hiddenClues: hiddenClues,
    decoys: 0,
    valueWeights: valueWeights,
    par: par,
    moveLimit: _moveLimit(par, levelNumber),
  );

  /// Levels 1 to 12 have no move budget (R3). Later levels get a generous one
  /// that tightens as the player learns.
  static int? _moveLimit(int par, int levelNumber) {
    if (levelNumber <= 12) return null;
    final limit = levelNumber <= 30
        ? par * 2 + 5
        : levelNumber <= 200
        ? (par * 1.9).ceil() + 4
        : (par * 1.8).ceil() + 3;
    return limit < 1 ? 1 : limit;
  }

  /// The smallest, most square box that holds [cells] cells in at most
  /// [maxSide] rows and columns.
  static (int, int) _boxFor(int cells, int maxSide) {
    (int, int)? best;
    var bestArea = 1 << 30;
    var bestShort = 0;
    for (var rows = 1; rows <= maxSide; rows++) {
      for (var cols = 1; cols <= maxSide; cols++) {
        final area = rows * cols;
        if (area < cells) continue;
        final short = rows < cols ? rows : cols;
        final better = area < bestArea ||
            (area == bestArea && short > bestShort) ||
            (area == bestArea && short == bestShort && rows >= cols);
        if (best == null || better) {
          best = (rows, cols);
          bestArea = area;
          bestShort = short;
        }
      }
    }
    return best ?? (maxSide, maxSide);
  }
}
