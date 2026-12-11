# DiceDoku — rules engine plan

Goal: replace the mock board controller with a real, tested rules engine. The
domain layer is pure Dart: no Flutter, no Riverpod, no assets.

## Layers

```
lib/features/game/
  domain/                  pure Dart, no Flutter imports
    models/                value objects and state
    engine/                the rules, sums and scoring
    domain.dart            barrel export
  data/
    sample_levels.dart     five hand-made levels
    level_repository.dart  LevelRepository + SampleLevelRepository
  application/
    game_controller.dart   Riverpod Notifier, the only mutable part
    game_state_mapper.dart domain -> BoardVisual / TrayVisual / ClueVisual
  presentation/            existing widgets, now driven by real state
```

## Domain classes

| File | Types |
| --- | --- |
| `models/position.dart` | `Position(row, col)` |
| `models/die_value.dart` | `DieValue` (1..6, validated), `DieValue.all` |
| `models/cell.dart` | `Cell(position, isHole)` |
| `models/placed_die.dart` | `PlacedDie(value, isLocked, isDecoy)` |
| `models/clue.dart` | `ClueSide`, `LineConstraint`, `SumConstraint`, `Clue` |
| `models/tray_stack.dart` | `TrayStack(value, count, isDecoy)` |
| `models/rule_set.dart` | `RuleSet` with every switch, `RuleSet.standard` |
| `models/level_definition.dart` | `LevelDefinition`, `LevelException` |
| `models/game_state.dart` | `GameState`, `GameSnapshot`, `GameStatus` |
| `models/clue_status.dart` | `ClueProgress`, `ClueStatus` |
| `models/action_result.dart` | `ActionResult` (sealed) + 8 results, `RejectReason` |
| `engine/line_sums.dart` | `LineSums` + `copyWithDelta` |
| `engine/game_engine.dart` | `GameEngine` (pure actions, evaluate, win/lose) |
| `engine/level_score.dart` | `LevelScore.stars`, `LevelScore.coins` |

`LineConstraint` is the extension point: a colour rule adds a subclass and a
`toJson` case. Nothing else in the engine assumes a sum.

## Engine actions

Each returns `(GameState, ActionResult)` and never mutates the input:

`newGame`, `placeFromTray`, `moveDie`, `removeToTray`, `undo`, `hint`,
`clearDecoys`, `reveal`, `evaluate`, `isWon`, `isLost`.

A rejection returns the same state, so a caller can use `identical`.

## Application layer

- `GameController` (Riverpod `Notifier<GameSessionState>`) owns one `GameState`
  plus UI-only state: selected tray stack, hint cell, invalid cell, trigger
  counters and the last rejection.
- `GameStateMapper.map` builds `BoardVisual`, `TrayVisual`, the clue visuals,
  moves left and the booster-ready flags. Pure, with unit tests.
- Play is tap only: tap a tray stack, tap an empty cell. Tap a placed non-locked
  die to return it to the tray. `CellDropTarget` stays the drag extension point.

## Test list (`test/domain`, pure Dart)

| File | Covers |
| --- | --- |
| `rules_model_test.dart` | position, die value, placed die, tray, cell, clue, score |
| `level_definition_test.dart` | every `validate()` error and the good cases |
| `line_sums_test.dart` | row/column sums, holes, decoys, delta updates |
| `game_engine_actions_test.dart` | place, move, remove and every reject reason |
| `game_engine_status_test.dart` | pending/matched/mismatch, hidden, win, lose |
| `game_engine_undo_test.dart` | undo, refund, history limit, undo after win |
| `game_engine_boosters_test.dart` | hint, clear decoys, reveal |
| `rule_set_test.dart` | every `RuleSet` flag |
| `serialization_test.dart` | level and state JSON round trips |
| `property_test.dart` | 500 seeded random sequences, invariants |
| `sample_levels_test.dart` | all five samples validate and win |

Target: 60+ tests, 90%+ line coverage of `lib/features/game/domain`.
