/// Stars and coins for a finished level.
abstract final class LevelScore {
  /// 3 stars at par or better, 2 stars up to 25% over par, else 1 star.
  static int stars({required int movesUsed, required int parMoves}) {
    if (parMoves <= 0) return 3;
    if (movesUsed <= parMoves) return 3;
    if (movesUsed <= (parMoves * 1.25).ceil()) return 2;
    return 1;
  }

  /// A small, flat reward: 20 coins a star, plus 20.
  static int coins({required int stars}) => 20 + stars.clamp(1, 3) * 20;
}
