/// Stars and coins for a finished level.
abstract final class LevelScore {
  /// 3 stars up to par plus three placements, 2 stars up to
  /// `ceil(par * 1.6) + 2`, else 1 star.
  ///
  /// A level with unlimited moves uses the same thresholds, so the limit never
  /// keeps anyone away from three stars.
  static int stars({required int movesUsed, required int parMoves}) {
    final par = parMoves < 0 ? 0 : parMoves;
    if (movesUsed <= par + 3) return 3;
    if (movesUsed <= (par * 1.6).ceil() + 2) return 2;
    return 1;
  }

  /// A small, flat reward: 20 coins a star, plus 20.
  static int coins({required int stars}) => 20 + stars.clamp(1, 3) * 20;
}
