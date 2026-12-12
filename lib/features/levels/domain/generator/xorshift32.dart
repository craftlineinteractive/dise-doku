/// A tiny seeded random source.
///
/// `Random()` and `Random(seed)` may change between Dart versions, so a level
/// generator that uses them could produce different levels after an upgrade.
/// This one is fixed in this file: the same seed always gives the same numbers.
class XorShift32 {
  XorShift32(int seed)
    : _state = (seed & 0xFFFFFFFF) == 0 ? 0x1F123BB5 : seed & 0xFFFFFFFF;

  int _state;

  /// The next 32 bit number.
  int nextInt() {
    var x = _state;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    _state = x & 0xFFFFFFFF;
    return _state;
  }

  /// A number from 0 to [max] - 1. Zero or less gives 0.
  int nextBelow(int max) => max <= 0 ? 0 : nextInt() % max;

  bool nextBool() => (nextInt() & 1) == 1;

  /// A number from 0 up to but not including 1, with 32 bits of resolution.
  double nextDouble() => nextInt() / 4294967296.0;

  /// A one-based index into [weights], picked in proportion to the weights.
  /// Weights must be zero or more and at least one must be positive.
  int pickWeighted(List<int> weights) {
    var total = 0;
    for (final weight in weights) {
      if (weight > 0) total += weight;
    }
    if (total <= 0) return 1;

    var roll = nextBelow(total);
    for (var i = 0; i < weights.length; i++) {
      final weight = weights[i];
      if (weight <= 0) continue;
      roll -= weight;
      if (roll < 0) return i + 1;
    }
    return weights.length;
  }
}
