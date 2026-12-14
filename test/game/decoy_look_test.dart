import 'package:disedoku/features/game/application/game_state_mapper.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/game/presentation/models/die_visual.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/level_fixtures.dart';

void main() {
  test('a decoy die draws exactly like a normal die', () {
    final level = decoyLevel();
    final game = const GameEngine().newGame(level);

    final view = GameStateMapper.map(game, const GameEngine().evaluate(game));

    // Both tray stacks of face 6 draw as normal dice.
    for (final slot in view.tray.slots) {
      expect(slot.die.kind, isNot(DieKind.decoy));
    }
    // The decoy stack still keeps its own flag for the rules.
    expect(view.tray.slots.where((slot) => slot.isDecoy), hasLength(1));
  });

  test('a decoy on the board draws like a normal die', () {
    final level = levelFrom(
      id: 'board-decoy',
      rows: const ['12', '34'],
      clues: const [(ClueSide.left, 0), (ClueSide.top, 0)],
    );
    final engine = const GameEngine();
    final start = engine.newGame(level);
    final dice = Map<Position, PlacedDie>.of(start.dice)
      ..[const Position(0, 0)] = PlacedDie(
        value: DieValue(1),
        isDecoy: true,
      );
    final state = start.copyWith(dice: dice);

    final view = GameStateMapper.map(state, engine.evaluate(state));
    final cell = view.board.cellAt(0, 0);

    expect(cell.die?.kind, DieKind.normal);
  });

  test('a hint die maps to the hint kind', () {
    final engine = const GameEngine();
    final (state, _) = engine.placeHint(
      engine.newGame(simple2()),
      const Position(0, 0),
      DieValue(1),
    );

    final view = GameStateMapper.map(state, engine.evaluate(state));

    expect(view.board.cellAt(0, 0).die?.kind, DieKind.hint);
  });
}
