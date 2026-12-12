import 'package:disedoku/features/game/data/level_repository.dart';
import 'package:disedoku/features/game/data/sample_levels.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('five samples, valid and with unique ids', () {
    expect(SampleLevels.all, hasLength(5));
    final ids = <String>{};
    for (final level in SampleLevels.all) {
      expect(ids.add(level.id), isTrue, reason: 'duplicate id ${level.id}');
      level.validate();
    }
  });

  for (final level in SampleLevels.all) {
    test('${level.id} wins by replaying its solution', () {
      const engine = GameEngine();
      var state = engine.newGame(level);
      expect(state.status, GameStatus.playing);
      expect(state.dice.length, level.lockedDice.length);

      for (final position in level.emptyPositions) {
        if (state.isWon) break;
        final value = DieValue(level.solutionValue(position));
        final (next, result) = engine.placeFromTray(state, value, position);
        expect(result, isA<Placed>(), reason: 'placing $value at $position');
        state = next;
      }

      expect(state.isWon, isTrue);
      expect(state.movesUsed, lessThanOrEqualTo(level.moveLimit!));
      expect(engine.evaluate(state).every((s) => s.isSatisfied), isTrue);
    });
  }

  test('the repository cycles the samples', () {
    const repo = SampleLevelRepository();
    expect(repo.levelFor(1).id, SampleLevels.all[0].id);
    expect(repo.levelFor(5).id, SampleLevels.all[4].id);
    expect(repo.levelFor(6).id, SampleLevels.all[0].id);
    expect(repo.levelFor(12).id, SampleLevels.all[1].id);
  });
}
