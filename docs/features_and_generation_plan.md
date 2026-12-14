# Features and generation — plan

Two parts. Part A is the rules, the engine and the level data. Part B is the
gameplay features and the screens. This document covers both; the work is
committed one sub-task at a time.

## Rules table

| Rule | Value | Where |
| --- | --- | --- |
| Unlimited moves | levels 1 to 10 have `moveLimit: null` | generator, engine (already) |
| Move limit | easy `ceil(par*2.2)+4`, medium `ceil(par*2)+3`, hard `ceil(par*1.7)+3` | generator |
| Decoys | a tray stack whose value is in no valid solution; looks like a normal die; no decoys before 11; 1 stack on ~15% easy, 35% medium, 55% hard; hard may hold 2 | generator, mapper |
| Hint die | `PlacedDie.isHint`; fixed like a locked die; placed by the solver; costs no move; clears the undo history | engine, hint planner |
| First hint | free once per level attempt; later hints need a rewarded ad and apply at once | controller, Part B |
| Undo | player moves only; hint and Clear Decoys empty the history | engine |
| Replace | a tray die or a board die onto an occupied normal cell: the old die returns to the tray, one atomic action, one undo step, `replaceCostsMoves` (1 move) | engine |
| Locked or hint target | rejected with the shake | engine |
| Clear Decoys | first use per level is free (`usedFreeAllowance`); later uses spend 1 from the mock inventory | engine + controller |
| Win | every clue matched; empty cells and unused tray dice are fine | engine (already) |

## Tier values (final numbers)

| Tier | Grid | Par | Tray values | Faces | Locked | Decoy | Hidden | Node cap |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| easy | 3x3 to 4x4 (3x3 to 3x4 before 30) | 1-3 (1-10), then 2-4 | 2-3 | 1-4 | 1-3 on ~30%, none on most | 0 before 11, then ~15% | 0 before 16, then ~10% | 150 |
| medium | 4x4 to 4x5 | 4-6 | 3 | up to 5 | none | ~35% | ~20% | 600 |
| hard | up to 5x5 | 5-7 | 3-4 | up to 6 | none | ~55%, 2 stacks | ~30% | 1500 |

- One level uses at most 4 distinct tray values, decoy stacks included.
- Filled cells are at most 60% of the playable cells.
- A playable cell lies on a clued line; every other slot is a hole.
- A clue target stays at or below 18.
- Every section of 100 levels holds exactly 45 easy, 40 medium and 15 hard
  levels in a seeded order, subject to the placement rules (levels 1-10 easy,
  11-30 easy or medium, the first level of a section easy, no two hard levels
  next to each other, never more than 3 non-easy levels in a row).
- The mix lives in `SectionDifficultyMix` so it can be tuned.

## Files

- `lib/features/game/domain/models/rule_set.dart` — `replaceCostsMoves`.
- `lib/features/game/domain/models/placed_die.dart` — `isHint`.
- `lib/features/game/domain/models/action_result.dart` — `Replaced`,
  `Hinted.returned`, `DecoysCleared.usedFreeAllowance`.
- `lib/features/game/domain/engine/game_engine.dart` — replace, hint
  placement, the undo barrier, the free Clear Decoys flag.
- `lib/features/game/application/game_controller.dart` — tap and drag map to
  replace; the first hint is free; Clear Decoys stays free once per attempt.
- `lib/features/levels/domain/solver/hint_provider.dart` — `plan()`: solve
  from the live board with locked and hint dice fixed, pick the solution that
  moves the fewest player dice, return the cell and its die.
- `lib/features/levels/domain/section_features.dart` — the feature list.
- `lib/features/levels/domain/generator/` — tiered generator, section mix,
  seeded order.
- `assets/levels/section_001.json` … `section_100.json` — 100 levels each,
  schema 3, compact.
- `tool/generate_levels.dart --all` — writes every section and a per-section
  table.
- `lib/features/dev_gallery` and `/dev/level-lab` — tier, locked, decoy and
  hidden info.

## JSON (schema 3)

```json
{"schemaVersion":3,"section":1,"firstLevel":1,"lastLevel":100,
 "levels":[{"id":1,"rows":3,"cols":3,"holes":[[0,0]],
   "locked":[{"r":1,"c":1,"v":2}],
   "clues":[{"id":"row-1","side":"left","line":1,"target":5}],
   "tray":[{"v":1,"n":2},{"v":2,"n":1}],
   "moveLimit":null,"par":2,
   "solution":[{"r":0,"c":1,"v":2}],
   "tier":"easy","difficulty":9}]}
```

Changes from v2: `tier` is written; `moveLimit` is explicit (`null` = no
limit); a decoy stack carries `"decoy":true`; the solution stays (the engine
validates against it and the lab shows it — it costs about 6% of a section).

## Measure of done

10000 levels in 100 sections with the 45/40/15 mix and the locked, decoy and
hidden rules, at most 4 distinct tray values per level, unlimited moves for
levels 1 to 10, engine actions for replace, hint and free Clear Decoys, and a
green `flutter analyze` and `flutter test`.
