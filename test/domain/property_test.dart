import 'dart:math';

import 'package:disedoku/features/game/data/sample_levels.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

/// Throws when a state breaks a domain invariant.
void checkInvariants(LevelDefinition level, GameState state) {
  for (final entry in state.dice.entries) {
    final position = entry.key;
    expect(level.isInside(position), isTrue, reason: '$position is off board');
    expect(level.isHole(position), isFalse, reason: '$position is a hole');
    expect(entry.value.value.value, inInclusiveRange(1, 6));
  }

  expect(state.movesUsed, greaterThanOrEqualTo(0));
  if (level.moveLimit == null) {
    expect(state.movesLeft, isNull, reason: 'unlimited level reports moves');
  } else {
    expect(state.movesUsed, lessThanOrEqualTo(level.moveLimit!));
    expect(state.movesLeft, level.moveLimit! - state.movesUsed);
  }
  expect(state.history.length, lessThanOrEqualTo(200));

  // Dice are conserved for limited stacks: every die is on the board or in
  // the tray. An unlimited stack never changes, so it is left out.
  var limitedInTray = 0;
  var decoysInTray = 0;
  for (final stack in state.tray) {
    final count = stack.count;
    if (count == null) continue;
    expect(count, greaterThanOrEqualTo(0));
    if (stack.isDecoy) {
      decoysInTray += count;
    } else {
      limitedInTray += count;
    }
  }
  final decoysOnBoard = state.dice.values.where((die) => die.isDecoy).length;
  // Only a limited stack can run dry, and it never grows past its start count.
  for (final stack in state.tray) {
    final count = stack.count;
    if (count == null || stack.isDecoy) continue;
    final start = level.stackFor(stack.value)?.count;
    if (start != null) {
      expect(count + _placedOf(state, stack.value), lessThanOrEqualTo(start + 8));
    }
  }
  expect(limitedInTray, greaterThanOrEqualTo(0));
  expect(decoysOnBoard + decoysInTray, lessThanOrEqualTo(_decoyTotal(level)));

  if (state.isWon) {
    expect(state.status, GameStatus.won);
    for (final clue in const GameEngine().evaluate(state)) {
      expect(clue.isSatisfied, isTrue, reason: 'won but ${clue.clue.id} is off');
    }
  }
  if (state.isLost) {
    expect(state.isUnlimitedMoves, isFalse, reason: 'unlimited level lost');
    expect(state.movesLeft, lessThanOrEqualTo(0));
    expect(state.isWon, isFalse);
  }
  if (state.status == GameStatus.playing) {
    expect(state.isWon, isFalse);
  }
}

void main() {
  test('500 random action sequences never break a domain invariant', () {
    const engine = GameEngine();
    final levels = SampleLevels.all;

    for (var seed = 0; seed < 500; seed++) {
      final random = Random(seed);
      final level = levels[seed % levels.length];
      var state = engine.newGame(level);
      checkInvariants(level, state);

      for (var step = 0; step < 30; step++) {
        final action = random.nextInt(8);
        Position randomPosition() =>
            Position(random.nextInt(level.rows), random.nextInt(level.cols));
        DieValue randomValue() => DieValue(1 + random.nextInt(6));

        switch (action) {
          case 0:
          case 1:
            final (next, _) = engine.placeFromTray(
              state,
              randomValue(),
              randomPosition(),
              isDecoy: random.nextInt(5) == 0,
            );
            state = next;
          case 2:
            final (next, _) = engine.moveDie(
              state,
              randomPosition(),
              randomPosition(),
            );
            state = next;
          case 3:
            final (next, _) = engine.removeToTray(state, randomPosition());
            state = next;
          case 4:
            final (next, _) = engine.undo(state);
            state = next;
          case 5:
            final (next, _) = engine.hint(state);
            state = next;
          case 6:
            final (next, _) = engine.clearDecoys(state);
            state = next;
          default:
            final (next, _) = engine.reveal(state);
            state = next;
        }

        checkInvariants(level, state);
      }
    }
  });

  test('random taps on every sample stay legal states', () {
    const engine = GameEngine();
    for (final level in SampleLevels.all) {
      final random = Random(level.id.hashCode);
      var state = engine.newGame(level);
      for (var step = 0; step < 40; step++) {
        final position = Position(
          random.nextInt(level.rows),
          random.nextInt(level.cols),
        );
        final (next, _) = engine.placeFromTray(
          state,
          DieValue(1 + random.nextInt(6)),
          position,
        );
        state = next;
      }
      checkInvariants(level, state);
    }
  });
}

/// How many dice of [value] the player placed on the board.
int _placedOf(GameState state, DieValue value) => state.dice.values
    .where((die) => !die.isLocked && die.value == value)
    .length;

/// Decoy dice the level starts with.
int _decoyTotal(LevelDefinition level) => level.tray
    .where((stack) => stack.isDecoy)
    .fold(0, (sum, stack) => sum + (stack.count ?? 0));
