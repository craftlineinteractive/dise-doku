import '../domain/domain.dart';

/// Pure helper: true when at least one clue became matched after an action.
abstract final class ClueMatchDetector {
  static bool becameMatched(
    List<ClueStatus> before,
    List<ClueStatus> after,
  ) {
    if (after.isEmpty) return false;
    final count = before.length < after.length ? before.length : after.length;
    for (var i = 0; i < count; i++) {
      final wasMatched = before[i].progress == ClueProgress.matched;
      final isMatched = after[i].progress == ClueProgress.matched;
      if (!wasMatched && isMatched) return true;
    }
    return false;
  }
}
