import 'package:disedoku/features/game/application/clue_match_detector.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

ClueStatus _clue(String id, ClueProgress progress) => ClueStatus(
  clue: Clue(
    id: id,
    side: ClueSide.left,
    lineIndex: 0,
    constraint: const SumConstraint(6),
  ),
  current: progress == ClueProgress.matched ? 6 : 0,
  progress: progress,
);

void main() {
  test('true when one clue becomes matched', () {
    expect(
      ClueMatchDetector.becameMatched(
        [_clue('a', ClueProgress.pending), _clue('b', ClueProgress.pending)],
        [_clue('a', ClueProgress.matched), _clue('b', ClueProgress.pending)],
      ),
      isTrue,
    );
  });

  test('true when a mismatch turns into a match', () {
    expect(
      ClueMatchDetector.becameMatched(
        [_clue('a', ClueProgress.mismatch)],
        [_clue('a', ClueProgress.matched)],
      ),
      isTrue,
    );
  });

  test('true once even when two clues match together', () {
    expect(
      ClueMatchDetector.becameMatched(
        [_clue('a', ClueProgress.pending), _clue('b', ClueProgress.pending)],
        [_clue('a', ClueProgress.matched), _clue('b', ClueProgress.matched)],
      ),
      isTrue,
    );
  });

  test('false when nothing was matched before or after', () {
    expect(
      ClueMatchDetector.becameMatched(
        [_clue('a', ClueProgress.pending)],
        [_clue('a', ClueProgress.mismatch)],
      ),
      isFalse,
    );
  });

  test('false when clues were already matched', () {
    expect(
      ClueMatchDetector.becameMatched(
        [_clue('a', ClueProgress.matched)],
        [_clue('a', ClueProgress.matched)],
      ),
      isFalse,
    );
  });

  test('false when an undo un-matches a clue', () {
    expect(
      ClueMatchDetector.becameMatched(
        [_clue('a', ClueProgress.matched)],
        [_clue('a', ClueProgress.pending)],
      ),
      isFalse,
    );
  });

  test('false at level start when both lists are pending', () {
    expect(
      ClueMatchDetector.becameMatched(
        [_clue('a', ClueProgress.pending)],
        [_clue('a', ClueProgress.pending)],
      ),
      isFalse,
    );
  });

  test('empty lists are safe', () {
    expect(ClueMatchDetector.becameMatched(const [], const []), isFalse);
    expect(
      ClueMatchDetector.becameMatched(const [], [_clue('a', ClueProgress.matched)]),
      isFalse,
    );
  });
}
