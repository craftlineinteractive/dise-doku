# Level rules v2 — plan

The first generator filled every box and handed the player one die per
placement. Version 2 changes four ideas: boxes may stay empty, the tray is a
small palette of reusable dice values, the difficulty follows a gentle five
level sawtooth, and levels live in JSON section files under `assets/levels/`.

## The six new rules

| Rule | Meaning |
| --- | --- |
| R1 empty cells | A level is won when every clue is matched. Cells may stay empty and tray dice may stay unused. |
| R2 tray palette | The tray shows only the 2 to 4 distinct values the level needs. `count == null` means unlimited, which old files may still use; a number means that many left, exactly as many as the solution needs of that face. Every new level writes counted stacks. |
| R3 moves | `LevelDefinition.moveLimit == null` means unlimited moves. Levels 1 to 12 are unlimited; later levels get `par * 2 + 5`, tightening to `par * 1.8 + 3`. `movesUsed` is still counted for stars. |
| R4 decoys | New levels have no decoys. The engine keeps the decoy code and the clear decoys booster. |
| R5 coverage | Every non-hole cell sits on a quoted row or a quoted column. A cell with no clue on either line must be a hole. |
| R6 reachable clues | A target is at most 18 and lies between the locked sum and the locked sum plus the free cells times the biggest palette value. |

All six are driven by `RuleSet` or `LevelDefinition`, so a future level can
turn one off without an engine change.

## Model changes

- `TrayStack.count` becomes `int?`. `null` is unlimited: placing never
  decrements, returning never increments. Limited stacks work as before.
- `LevelDefinition.moveLimit` becomes `int?`. `validate()` gains R2, R5 and R6
  and stops demanding a value for every empty cell.
- `GameState.movesLeft` becomes `int?`, and `isUnlimitedMoves` is exposed for
  the UI. `isLost` is always false when moves are unlimited.
- `LevelDefinition.schemaVersion = 2`. Level, game state and game snapshot JSON
  write it. No version 1 writer exists, so only version 2 is read.

## The wave

Within every group of five levels, levels 1 to 4 are easy and level 5 is a
small peak. Every peak is a little harder than the one before, up to a global
ceiling, and the level after a peak drops back down. No two hard levels sit
next to each other.

- Level 1: three cells in a row, one clue, one locked die, place one (par 1).
- Level 2: place 2, level 3: 2x2 or 1x4 with 2 placements, level 4: 3x3 with
  holes and 2 placements, level 5: first peak, 3 placements, two clues that
  cross.
- 6 to 9: two or three placements; 10: peak, four placements.
- After level 30 the peak is at most five placements and normal levels are
  three or four. The grid grows to 4x4 by level 40, then 5x5.
- Filled cells are at most 70% of the non-hole cells in levels 1 to 4 and at
  most 55% later, so empty boxes are common.
- At most one hidden clue, only from level 31, and only in one level of four.
- Locked givens are 50 to 60% of the filled cells early, 35 to 45% later.
- Values are mostly 1 to 4. A 5 or a 6 appears at most once per level and only
  after level 10.

`DifficultyScorer` becomes a 0 to 100 number with a ceiling of 35 for every
level up to 2000.

## Files

| Path | Change |
| --- | --- |
| `lib/features/game/domain/models/tray_stack.dart` | nullable count |
| `lib/features/game/domain/models/level_definition.dart` | nullable move limit, R2/R5/R6, schema version |
| `lib/features/game/domain/models/game_state.dart` | nullable moves left, unlimited flag |
| `lib/features/game/domain/engine/game_engine.dart` | unlimited moves, unlimited stacks |
| `lib/features/game/domain/engine/level_score.dart` | new star thresholds |
| `lib/features/game/application/game_state_mapper.dart` | palette tray only |
| `lib/features/levels/domain/difficulty_curve.dart` | sawtooth rewrite |
| `lib/features/levels/domain/generator/level_generator.dart` | empty cells, palette, R5, R6 |
| `lib/features/levels/domain/solver/level_solver.dart` | palette solver with an empty option |
| `lib/features/levels/domain/solver/hint_provider.dart` | palette hints |
| `lib/features/levels/data/asset_level_repository.dart` | new |
| `tool/generate_levels.dart` | new |
| `assets/levels/section_001.json` … `section_010.json` | new |

## JSON

`assets/levels/section_001.json` holds levels 1 to 100. Keys are short, the
file is compact and one section stays under 150 KB.

```json
{
  "schemaVersion": 2,
  "section": 1,
  "firstLevel": 1,
  "lastLevel": 100,
  "levels": [
    {
      "id": 1,
      "rows": 1, "cols": 3,
      "holes": [],
      "locked": [{"r": 0, "c": 0, "v": 2}],
      "clues": [{"id": "r0", "side": "left", "line": 0, "target": 5}],
      "tray": [{"v": 2}, {"v": 3}],
      "moveLimit": null,
      "par": 1,
      "solution": [{"r": 0, "c": 1, "v": 3}],
      "difficulty": 4,
      "tags": []
    }
  ]
}
```

`par` is the number of placements the solution makes. `tray` entries carry
`n` only for limited stacks.

## Tests

- Every level in every section: parses, validates, is solvable, replays the
  stored solution through the engine to a win, par equals the solution size,
  filled ratio is under the limit, 2 to 4 tray values, unlimited moves for
  1 to 12 and a limit after, star thresholds.
- Sawtooth: the fifth level of each group scores above the four before it, the
  level after a peak scores lower, no level above 35 up to 1000.
- Determinism: regenerating sections 1 to 3 matches the committed bytes.
- Repository: lazy load, cache of 3, preload near the section end, corrupt
  file and past-the-end fallback.
- Engine: win with empty cells, win with unused tray dice, the same value used
  many times, unlimited moves never losing, limited stack decrement and undo.
- Performance: one section loads and parses in under 40 ms on average.
