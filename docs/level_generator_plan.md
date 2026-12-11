# Level generator plan

Every level number from 1 to 100000 produces the same easy, solvable level on
every device and every run. The five hand-made sample levels stay in the app
only as a test fixture and as the emergency fallback.

## Files

| File | What it holds |
| --- | --- |
| `lib/features/levels/domain/difficulty_curve.dart` | `LevelParams`, `LevelTier`, `DifficultyCurve.paramsFor` |
| `lib/features/levels/domain/generator/xorshift32.dart` | Tiny seeded random source |
| `lib/features/levels/domain/generator/level_generator.dart` | `LevelGenerator`, `GeneratedLevel`, `GenerateReport` |
| `lib/features/levels/domain/solver/level_solver.dart` | `LevelSolver`, `SolveResult` |
| `lib/features/levels/domain/solver/difficulty_scorer.dart` | `DifficultyScorer` |
| `lib/features/levels/domain/solver/hint_provider.dart` | `HintProvider`, `PlaceSuggestion`, `RemoveSuggestion` |
| `test/levels/*` | Curve, generator, solver, hint, sweep, table and repository tests |
| `lib/features/levels/data/generated_level_repository.dart` | `GeneratedLevelRepository` with an LRU cache and prewarm |
| `lib/features/dev_gallery/level_lab_page.dart` | Debug-only `/dev/level-lab` |

## Algorithm

1. `DifficultyCurve.paramsFor(n)` gives the box, dice count, locked count,
   value weights, hidden clues and decoys.
2. Seed: xorshift32 over `hash(0x5EEDC0DE, n, attempt)`. No `Random()`, so the
   result cannot change between Dart versions.
3. **Shape**: grow `dice` cells inside the box, each new cell touching the
   shape. The growth prefers cells with many filled neighbours, so the shape is
   a compact blob, not noise. Trim to the bounding box. Reject a shape that is
   one row or one column wide, has an isolated cell, or has more holes than a
   quarter of the box.
4. **Solution**: every cell gets a die. Values come from the tier weights, with
   a cap on 5s and 6s (at most one in four dice on the easy tiers).
5. **Clues**: one sum clue for every row and every column that holds a die.
   The side is random (left or right for rows, top or bottom for columns). The
   target is the sum of the solution, so it cannot drift. A level is rejected
   if a target is above 18, or if two lines can only be reached with all 6s.
6. **Givens**: pick `locked` dice greedily, preferring a die that leaves a line
   with exactly one empty cell. That is the player's obvious first step.
7. **Tray**: one stack per needed value, count from the solution. Decoys are an
   extra stack of a value the solution does not use, so removing them can never
   break the puzzle.
8. **Hidden clues**: only where the params allow, only on a line with two or
   more cells, at most one.
9. **Budget**: `par = dice - locked`. Moves: `ceil(par * 2) + 4` up to level 20,
   `ceil(par * 1.7) + 3` after. Stars: 3 at `par + 2`, 2 at `ceil(par * 1.5)`,
   else 1.
10. **Check**: `validate()`, then the solver. Accept when the solver finds one
    to twelve solutions with a small search and the level has an obvious first
    step. Otherwise the next attempt, then the relaxed params, then the sample
    fallback. The generator never throws to the UI.

## Difficulty table (final numbers)

| Levels | Box | Dice | Locked | Hidden | Decoys | Moves | Score seen |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1-3 | 2x2 | 3-4 | 2-3 (67-75%) | 0 | 0 | `ceil(par*2)+4` | 3-5 |
| 4-10 | 2x2-3x3 | 4-6 | 2-3 (40-50%) | 0 | 0 | `ceil(par*2)+4` | 7-13 |
| 11-20 | 3x3 | 6-8 | 2-3 (29-38%) | 0-1 | 0-1 | `ceil(par*2)+4` | 13-21 |
| 21+ | 3x3-3x4 | 7-10 | 2-3 (25-35%) | 0-1 | 0-2 | `ceil(par*1.7)+3` | 15-32 |

The score column is what `DifficultyScorer` gives those levels; the hard
ceiling is 45 and nothing from 1 to 2000 came near it.

The plateau repeats a four level wave (8, 7, 8, 10 dice), so it never gets
harder, only a little different. No boss levels.

**Grid note.** A 5x5 board with 10 dice has 15 holes, 60% of the box, and looks
half empty. This generator keeps holes at or below a quarter of the box, so the
widest board is 3x4 and the biggest board is 12 cells. The 4x4, 4x5, 5x5 and 6x5
caps in the brief are therefore never reached. If you want wider boards later,
either the dice count must rise (15 or more for a full 5x5) or the hole rule
must relax to roughly 40%.

**Timing.** A level takes about 50 us on average and 1.2 ms at worst for levels
1 to 500 on a laptop, in the JIT. On the emulator after warm up it is 1.6 to 3
ms; the very first level after a cold start takes 70 to 250 ms in a debug build
because the Dart code is not compiled yet. That first call happens inside the
lab or on the game screen behind the existing `GameLoader`.

**Hint and clue colour.** The game screen runs the engine with
`underTargetShowsMismatch = false`, so a half-built line stays neutral and only
a line past its target turns red. A hint comes from the solver on the live
board and asks for a wrong die back when the board is a dead end.

## Solver

Backtracking over the engine model. The state is the fixed dice (givens plus
what the player placed) and the tray. Variables are the empty playable cells.
For each clue line the solver keeps the partial sum and prunes when the sum is
already over the target or cannot reach it with the largest remaining dice. It
picks the cell in the most constrained line first and tries values in ascending
order. Every node counts, and a stopwatch aborts at the budget.

- `solve(level)` / `countSolutions(level, limit)`.
- `solveState(game)` starts from the board as the player left it, so a hint is
  always based on the real position.
- Easy acceptance: one to twelve solutions, under 200 nodes up to level 20 and
  under 2000 after, and at least one obvious first step. In the 1 to 2000 sweep
  the deepest search needed 26 nodes and 2 solutions was the most seen.

## Score

`DifficultyScorer` adds up dice count, locked ratio, solver nodes, hidden
clues, decoys and grid size into 0-100. Every level from 1 to 1000 stays at or
below the easy ceiling of 45.

## Tests

- `test/levels/difficulty_curve_test.dart`: every range and cap from the table.
- `test/levels/generator_test.dart`: determinism over 100 calls, shape rules,
  clues, givens, tray, decoys, hidden clues, targets.
- `test/levels/solver_test.dart`: solve and count on the samples and generated
  levels, pruning limits, state solving.
- `test/levels/easy_sweep_test.dart`: levels 1 to 2000 validate, solve, win
  through the engine inside the move limit, and respect every range rule.
- `test/levels/hint_provider_test.dart`: correct placements only.
- `test/levels/level_table_test.dart`: writes `docs/level_table.md`.
- `test/levels/generated_repository_test.dart`: cache, fallback, determinism.
