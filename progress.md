# Progress log — DiceDoku UI kit

## Done
- **Tokens**: `lib/core/theme/` — colors, gradients, radii, spacing, shadows, durations, curves, text styles, `AppTheme` (M3, NoSplash, transparent highlight, no Material page transitions).
- **Feedback hooks**: `UiFeedback` + `NoopUiFeedback` + `uiFeedbackProvider`; every interactive widget calls it (`tap`/`toggle`/`dialogOpen`/`dialogClose` wired now).
- **Background**: `GameBackground` — sky gradient, 9 blurred bokeh circles + 3 dice silhouettes in one painter, single controller, RepaintBoundary, stops on `inactive/paused/hidden`, honours reduce-motion.
- **Layout**: `GameScaffold` (SafeArea, top/bottom/floating slots, keyboard inset), `GameTopBar`.
- **Icons**: `AppIcon` (26 roles; SVG/PNG from `AppAssets`, tinted, 48 px PNG cap, cached bytes, painted fallback) + code-drawn hintBulb/eye/vibration/play/gift/noAds. Heart, coin and dice shapes drawn in code.
- **Buttons**: shared `PressableScale`/`PressableSink`; `GameButton` (primary/secondary/danger/gold/ghost; large/medium/small; icon, loading, disabled, expand; `GameButton.watchAd`), `IconGameButton`, `BoosterButton`.
- **Panels/popups**: `GamePanel` light/dark/inset, painted `RibbonHeader` + `GameSectionTitle`, `showGameDialog` (blurred barrier, ribbon tab, corner close, overshoot), Confirm/Info/Reward (Lottie slot)/NoHearts dialogs, `showGameBottomSheet`, queued `GameToast`.
- **Indicators/controls**: `HeartIndicator` (+pulse/break controller), `CoinIndicator`, `StarRating`, `GameProgressBar`, `CountBadge`, `GameLoader`, `GameSwitch`, `GameSlider`.
- **Routing**: `gamePage`/`gamePopPage`/`gameRoute`, placeholder GoRouter, release placeholder, `main.dart` with ProviderScope + text-scale clamp.
- **Gallery**: `/dev/ui-gallery` with all sections and a 1.0–1.5 text-scale slider.
- **Tests**: 7 widget test files + goldens (button variants, panel variants, heart, stars 0–3).

## Verified
- `flutter analyze` — No issues found.
- `flutter test` — 32/32 passing (incl. 7 goldens).
### Performance (profile mode, Android 16 x86_64 emulator, host GPU)
- Measured with a temporary `lib/perf_probe.dart` entrypoint (now deleted) that logged SchedulerBinding frame timings in windows of 64 frames.
- 38 windows recorded: `fps` 57.1–60.0 (mostly 59–60), `build` 0.65–1.51 ms, `raster` 13.9–16.4 ms.
- Raster sits at the 60 Hz vsync interval (~16.1 ms), so the pipeline is vsync-bound, not work-bound: the frame work fits inside the 16.6 ms budget and the frame rate holds 60.
- Caveat: this is an emulator with a translated host GPU. `dumpsys gfxinfo` reports 0 frames for Flutter and `SurfaceFlinger --latency` returns only the refresh line, so a true device frame-time histogram could not be captured. The numbers above are window averages of real frame timings, not a device-grade profile.

## Game visuals (phase 2)
- **View models**: `DieVisual`, `ClueVisual`, `BoardCellVisual`, `BoardVisual`, `TrayVisual` in `lib/features/game/presentation/models`, each marked as a UI view model. `MockBoards` builds four boards (simple 4x4, staggered 5x5, locked, hidden + decoys) and a tray with two used-up slots.
- **Dice**: `DiePainter` draws the cream face, lip, gloss, shaded pips (value 1 red) and the locked/decoy/ghost variants. `DiceWidget` adds the lock and decoy corner badges and the land/shake/poof/wiggle wrappers.
- **Cells**: `CellPainter` draws the inset cell with inner shadow plus green hover, red invalid and pulsing gold hint rings. Holes are skipped but keep their grid slot.
- **Clues**: `ClueTile` (pending navy-grey, matched green + check, mismatch red + cross, hidden grey + "?" shimmer) and `AnimatedClueTile` (colour cross-fade, number tween, check pop, sparkle ring, reveal flip).
- **Board**: `BoardView` solves the cell size from the box and places cells and clue gutters; each cell and clue is keyed, each die and clue sits in a `RepaintBoundary`. `CellDropTarget` is the marked drag extension point.
- **Tray and HUD**: `DiceTray`/`TraySlot` (ghost slot, dark count badge, selected lift), `DiceFloatingGhost`, `BoosterBar`, `GameHud`.
- **Preview**: `/dev/game-preview` with the board picker, 360x640/390x844/430x932 toggle, text-scale slider and the throwaway `DemoBoardController` (tap a tray die, tap a cell).

## Fixed while building phase 2
- **Yellow double underlines on text**: `MaterialApp` sets Material's error text style as `DefaultTextStyle`, so any `Text` outside a `Material` got a red monospace underline. `GameScaffold`, `GamePanel` and the test helper now set the game body style instead. Every existing kit golden was regenerated without the underline.
- **Blank restart and undo icons**: `restart.svg` and `undo.svg` had no `viewBox` and their paths live around -27..29, so almost nothing was visible. Added `viewBox="-28 -27 57 52"` and dropped the empty `<defs/>`.
- **Cut HUD title**: `GameTopBar` now scales its title down with `FittedBox` instead of ellipsizing, so "Level 7" stays whole next to the moves pill and hearts on a 360 wide phone.

## Verified (phase 2)
- `flutter analyze` — No issues found.
- `flutter test` — 56/56 passing (24 new game tests, 9 of them goldens).
- Game goldens inspected by eye: dice faces and kinds, four clue states, all four mock boards at 360x640, tray with ghost slots.
- Profile run on the Android emulator, `/dev/game-preview`, 32 taps across the board in about 6 s: `fps` 60–61, `build` 0.5–4.6 ms, `raster` 14–16 ms, one window dipped to 57.3 while the taps were landing. Same emulator caveat as the kit: the raster thread waits on the 60 Hz vsync and `dumpsys gfxinfo` gives no usable frame history.

## Pages (phase 3)
- **Routing**: all nine routes with `gamePage`, splash as the initial route, `NotFoundPage` as the router error page, typed `AppNavigation`, debug-only dev routes. Routes with parameters use `gameRoute(stateBuilder:)` because `GoRouterState.of` is only valid inside the page builder.
- **Mock state**: `playerMockProvider` (coins 240, hearts 3/5, level 7, stars, boosters, tutorial flag), `settingsMockProvider` (+ `reduceMotion`), `shopMockCatalogProvider`, `dailyRewardMockProvider`, `levelsMockProvider` (120 levels, 30 per world), `gameScreenMockProvider`. Each file is marked "MOCK - replace in logic phase".
- **Splash**: drop-in wordmark, sweep, loader, 1.6 s minimum, `_preload()` hook.
- **Home**: wallet, hearts + countdown, settings, logo with 3 bobbing dice, pulsing PLAY, level label, four round actions (reward dot), version text, double-back to exit.
- **Levels**: winding road painted per 10-level chunk, reverse order (level 1 at the bottom), opens at the current level, completed/current/locked nodes with mini stars, pulsing ring and pointer, shake + toast for locked, per-world pastel gradient and banner.
- **Game shell**: HUD, board demo, tray, boosters with empty dialog, leave/restart confirms, tutorial on level 1 only, debug Force win / Force lose.
- **Result flows**: WinDialog (3 stars, moves vs par, coin count-up, confetti fallback, Next/Replay/x2 ad/Home), LoseDialog (sad die, heart break, Retry · 1 heart, +3 moves ad, Home), BoosterEmptyDialog, daily reward calendar with claim → RewardDialog.
- **Settings / credits**: four toggles, links with InfoDialogs, reset confirm, version; credits page loads `assets/credits/CREDITS.md` with a tiny parser and has loading/error/retry states.
- **Shop**: game tab bar, cards with code-drawn art and badges, restore button, purchase → toast.
- **Shared**: `PageHeader`, `GameTabBar`, `StaggeredEntrance`, `TutorialOverlay`, `ConfettiLayer`. `GameLogo` stays in the splash feature. `DemoBoardController` moved to `features/game/data/mock/`.

## Fixed while building phase 3
- `BoosterButton` was disabled at 0, so the empty dialog was unreachable. Added `allowEmpty` / `allowEmptyTaps`.
- `PageHeader` overflowed at 360 px with 1.3x text; the ribbon is now flexible and the levels/shop headers use compact indicators (no plus button).
- `OutlinedText` has three `Text` layers, so `find.text` in tests must use `.first` or `findsWidgets`.
- The old `widget_test.dart` expected the dev gallery at boot; it now boots into splash and a second test opens the gallery by route.
- Lose dialog title was white on cream: now red with a navy stroke.
- Settings chevrons pointed left; flipped.
- Dialog ribbons ("Daily reward", "Level complete!") showed Material's yellow error underline, because the ribbon sits outside the panel. `GameDialog` now sets `DefaultTextStyle` around the whole shell.

## Verified (phase 3)
- `flutter analyze` — No issues found.
- `flutter test` — 105/105 passing, including 7 new page goldens and 18 layout runs.
- Page goldens inspected by eye: home, level map, shop coins, settings, win, lose, daily reward.
- Device pass on `emulator-5554` (1440x3120, density 560) in profile mode: splash → home → level map (scrolled to level 1) → daily reward dialog all render correctly, and the game screen shows the board, tray and boosters.

### Performance (profile mode, same emulator, temporary `lib/perf_probe.dart`, deleted again)
- The probe logs 64-frame windows: `fps` (frames / window span), mean `build` and `raster`.
- Home idle (floating dice + logo sweep + PLAY pulse): 32–38 fps, build 2.3–3.1 ms, raster 12–16 ms.
- Level map after three fast swipes: 30–37 fps, build 2.3–3.3 ms, raster 13–16 ms.
- Game screen idle: 32–37 fps; tray tap plus four cell taps: 19–37 fps, raster up to 24.8 ms.
- Daily reward dialog open/animated: 34 fps.
- Cold start window (splash + first frames): 6.9 fps, raster 47 ms — startup only.
- Reading: JS/build stays at 2–4 ms, raster is 12–16 ms, so build + raster lands just over the 16.6 ms vsync budget and the app falls to every second vsync (≈30 fps). It is raster-bound on this emulator's GLES path with the full-screen blurred background at native 1440x3120, not work-bound in the Dart code. The earlier 60 fps figure came from `/dev/game-preview`, which renders the game into a 360x640 box. A real device, or lowering the emulator resolution, is the next thing to measure.

## Open items
- Audio/haptics implementation (only the hook exists).
- Lottie JSONs (slot reserved in `RewardDialog`).
- Real drag-and-drop (`CellDropTarget`), real rules and level data, and the domain mapping of the view models.
- `GameSlider` thumb and other kit goldens were regenerated after the `DefaultTextStyle` fix; no other visual changed.

## Phase 4 — flat redesign (done)

Direction: simple, flat, 2D, game-like. Big rounded corners, Lilita One, saturated flat colour, bouncy press, no 3D.

- **Level map removed.** No `/levels` route, no levels feature, no Home "Levels" button. Progression is linear; `currentLevelProvider` lives in the player mock and PLAY opens it. Win "Next level" goes to level + 1.
- **Tokens.** `AppColors` lost every lip/gloss colour; `AppGradients` keeps the sky only; `AppShadows` keeps one overlay shadow; `GameColors` is flat and `GameGradients` is gone.
- **Kit.** `GameButton`/`IconGameButton`/`BoosterButton` use a solid fill and a scale-0.95 + darken press. `GamePanel` is a flat fill. `GameDialog` lost the ribbon, the blur and the corner tab, gained a plain title and a small flat close button. `PageHeader` is back + bold text. `ChunkyFace`, `RibbonHeader`, `release_placeholder.dart` and `bokeh_painter.dart` are deleted.
- **Type.** `OutlinedText` draws plain text; every stroke and shadow argument is gone. Plain bold text, white on colour, navy on light.
- **Game art.** Flat rounded die with flat pips (1 stays red), cells a clearly darker flat blue-grey, state shown by fill tint; clue tiles flat with flat check/cross badges and filled sparkle dots; flat board panel, tray, selected slot and moves pill.
- **Pages.** Home has no version text and three actions (Reward with a red dot, Shop, No ads). Settings keeps the version label above the banner. Shop, daily reward, splash and the background are flat; the background no longer animates.
- **Banner.** `BannerSlot` reserves 60 px at the bottom of every screen except splash, collapses to 0 when ads are disabled, and shows a debug placeholder. The AdMob hook is marked in the file.
- **Layout at 360x640 with the 60 px banner:** the 4x4 game board solves to a 44 px cell (the minimum allowed is 24 px), and both result dialogs fit without scrolling.
- **Dialogs.** Win: stars, moves/par/coins in one line, Next level, x2 coins, two icon buttons. Lose: die on a flat tile, hearts, Retry, +3 moves, Home icon. Both fit 360x640 without scrolling.

### Verified (phase 4)
- `flutter analyze` — No issues found.
- `flutter test` — full suite passing, including the new banner-slot tests and a 42-case layout matrix (7 routes × 3 sizes × 2 text scales) plus three dialog-size runs.
- Goldens regenerated and reviewed: home, shop coins, settings, win, lose, daily reward, dice faces/kinds, clue states, four boards, two trays, and the kit goldens.
- Device pass on `emulator-5554` (profile): home, game, leave dialog, settings, shop, daily reward. The banner area is reserved empty space in profile builds, as designed.
- Grep for `BorderSide`, `Border.all`, `BackdropFilter`, `MaskFilter`, `ShaderMask`, `ribbon` outside the allowed exceptions: clean (one flat `Border.all` in the dev-only preview controls was removed).
- Perf: see `docs/perf.md`. The game screen now produces no frames while idle; home is 35–48 fps and the remaining cost is raster on the emulator GPU.

### Open items (phase 4)
- Real-device fps pass (needs a phone on USB).
- AdMob banner view, interstitial and rewarded hooks behind the reserved slot.

## Rules engine (phase 5)
- **Models** (`lib/features/game/domain/models`): immutable and Equatable, with `toJson`/`fromJson`. `DieValue` validates 1..6. `LevelDefinition.validate()` collects every problem (bad clue line, all-hole line, hole or locked clash, duplicate ids, tray too small for the solution, a solution that does not solve a clue, par above the move limit).
- **Engine** (`lib/features/game/domain/engine`): `GameEngine` is pure and returns `(state, result)`; a rejected action returns the same state. `LineSums` sums rows and columns in one pass and updates only the changed lines. `LevelScore` gives stars from moves vs par.
- **Rules**: `RuleSet` holds every switch (move costs, undo refund, locked movement, decoy sums, loss at zero moves, reveal-all, undo depth). Defaults ship.
- **Levels**: five hand-made samples with targets and tray derived from the solution, plus `SampleLevelRepository`.
- **Tests**: 136 pure-Dart tests in `test/domain`, coverage 625/690 lines (90.6%) of `game/domain` from these alone, 648/690 (93.9%) with the application tests; 30 more for the mapper and the controller in `test/application`. Full suite: 303.
- **Docs**: `docs/rules_engine_plan.md`, `docs/game_rules.md`.
- **Screen**: `GameController` (Riverpod `Notifier`) and `GameStateMapper` drive the board, tray, clues, moves pill and dialogs. Tap a tray stack then an empty cell; tap a placed die to send it back. A refused tap shakes the cell and toasts the reason. Stars come from `LevelScore`, coins from the star count, and the player mock records the best stars and unlocks the next level. `DemoBoardController` and `gameScreenMockProvider` are deleted; the dev preview now runs the real engine on the sample levels.
- **Device pass** (`emulator-5554`, debug): all five sample levels won by tapping (board geometry read from the semantics tree), a real out-of-moves loss, hint, undo (move refunded), reveal (one clue flips, the other stays hidden) and clear decoys (tray and board) all checked on screen. Win and lose dialogs show real moves, par and coins. Game screen checked at 360x640: everything fits, the tray wraps to two rows, the banner slot stays reserved.
- **Fixed on device**: "Next level" reused the page state and kept the old board; `didUpdateWidget` now reloads the level, and the screen shows the loader until the new session matches the route. The debug Force win/lose buttons covered the board at 360x640, so they are gone; the tests drive `debugSolve`/`debugExpendMoves` through the controller instead.

## Level generator (phase 6)
- **Plan**: `docs/level_generator_plan.md` (files, algorithm, difficulty table, solver, score, tests).
- **Rules**: `RuleSet.underTargetShowsMismatch` (default on). Off, only a line past its target is red; an under-target line stays neutral.
- **Curve**: `DifficultyCurve.paramsFor(n)` returns `LevelParams`: box, dice, givens, hidden clue cap, decoy cap, value weights, par and move limit. Levels 1-3 use 3-4 dice with 60%+ given, 4-10 grow to 6 dice, 11-20 add 6-8 dice and the first hidden clue and decoy, 21+ plateau at 7-10 dice on a four level wave. Holes stay at or below a quarter of the box, so boards run from 2x2 to 3x4.
- **Generator**: deterministic xorshift32 seeded by a fixed salt and the level number, a compact square-ish blob, values from tier weights with 5s and 6s capped, one derived sum clue per line, givens that leave a single open cell, a tray of exactly the needed dice and decoys on unused faces. Every candidate is validated and solved; a bad one retries with a new sub-seed, then with relaxed params, then the sample fallback. About 50 us per level, worst 1.2 ms.
- **Solver and score**: backtracking with line-sum pruning and a node/time cap; `DifficultyScorer` stays at or below 45 (hardest seen: 32 over levels 1 to 2000, deepest search 26 nodes).
- **Hints**: `HintProvider` solves from the live board in a 20 ms budget and asks for a wrong die back on a dead end. The hint booster uses it and the page says which of the two it got.
- **Repository**: `GeneratedLevelRepository` serves every number, keeps 50 levels in an LRU cache, pre-builds the next three in a background isolate and falls back to the samples if generation ever fails. The game screen now runs the generated levels; the samples stay as the fallback.
- **Clue colour**: the game screen runs with `underTargetShowsMismatch = false`, so a half-built line stays neutral; only a line past its target turns red. The engine default stays strict.
- **Dev lab**: `/dev/level-lab` (debug only) shows any level with its stats, solves it on the engine and opens it in the game. `flutter run --dart-define=INITIAL_ROUTE=/dev/level-lab` starts there.
- **Tests**: `test/levels` covers determinism, the curve, the generator, the solver, hints, the repository, a 1 to 2000 sweep and `docs/level_table.md`.
- **Device pass** (`emulator-5554`, debug, final build): levels 1 to 12, 40, 100, 500 and 1000 all won by tapping alone, at 0 hints; the largest generated board fits 360x640 with the banner slot reserved, and the win dialog appears on every level. Next level swapped boards with no loader in sight.

## Level rules v2 (step 1)
- **Plan**: `docs/level_rules_v2_plan.md` (six rules, model changes, wave, JSON, tests).
- **Models**: `TrayStack.count` is now `int?` (`null` = unlimited palette stack); `LevelDefinition.moveLimit` is `int?` (`null` = unlimited moves); `GameState.movesLeft` is `int?` with an `isUnlimitedMoves` flag. Level and game state JSON carry `schemaVersion: 2` and use the short section keys (`v`/`n`, `r`/`c`/`v`, `par`, `moveLimit`). Version 1 is refused.
- **Validate**: R2 (2 to 4 palette faces, a limited stack keeps one spare), R5 (every playable cell is on a quoted line), R6 (target at most 18 and between the locked sum and the reachable maximum), and `parMoves == solution.length`. Empty cells are allowed.
- **Engine**: a win is still "every clue matched"; unlimited moves can never lose, unlimited stacks never decrement, undo and jammed trays still work.
- **Stars**: 3 up to `par + 3`, 2 up to `ceil(par * 1.6) + 2`, else 1, for both move kinds.
- **UI (minimal)**: the tray draws only the palette faces, an unlimited slot has no count badge and never fades, and the moves pill shows an infinity sign when the level has no limit.
- **Samples and fixtures**: retuned to rules v2 (3x3 boards, small faces, auto-added clues so R5 holds).
- **Tests**: 429 pass; `test/domain/rules_v2_test.dart` proves R1 to R3 (win with empty cells, win with unused tray dice, one value placed three times, unlimited moves never losing, limited decrement and undo).

## Level rules v2 (steps 2 to 5)
- **Solver**: `LevelSolver` now treats every empty cell as a variable that either takes a palette face or stays empty. Empty branches are free, placement branches are counted as nodes, and a line is pruned when it is over its target or can no longer reach it with the biggest face. `maxPlacements` caps a search at par; `SolveResult.smallest` returns the solution with the fewest dice.
- **Curve**: a five level sawtooth. Levels 1 to 4 are easy, level 5 is a peak; every peak asks for one placement more than the four before it, up to five placements. Level 1 is a 1x3 row with one placement. Levels 1 to 12 have no move budget, later levels get `par*2+5` narrowing to `par*1.8+3`. Boards grow to 4x4 and then 5x5, empty boxes are common (at most 70% filled early, 55% later), givens are 50 to 60% early and 35 to 45% later, big faces are capped at one per level.
- **Score**: `DifficultyScorer` is a 0 to 35 number; every level up to 2000 stays at or under the ceiling and every peak scores above the four levels before it.
- **Generator**: builds a compact cell blob, picks the cells that hold a die so every cell sits on a clued line (R5), assigns palette values, locks the givens so one line needs a single placement, derives one clue per line that holds a die, writes the palette (unlimited to level 30, counted with a spare after), and accepts only levels the solver finishes under 150 nodes (1 to 30) or 800 nodes (later) with an obvious first step and a solution no bigger than par.
- **Sections**: `tool/generate_levels.dart --sections 10` writes `assets/levels/section_001.json` to `section_010.json`, 100 levels each, about 61 KB per file. `AssetLevelRepository` reads a section on demand, parses it in a background isolate, keeps the three newest sections and falls back to the samples on a missing or corrupt file. `main` preloads section 1.
- **Wiring**: `levelRepositoryProvider` now serves the asset repository; the lab shows the section, the tags and the peak flag.
- **Tests**: new `test/levels/asset_repository_test.dart` (paths, cache of three, preload across a section edge, missing and corrupt files, fallback, real section parse under 40 ms). The curve, generator, solver, hint, sweep and table tests were rewritten for v2; the sweep runs levels 1 to 2000.


## Game UI fix pass (phase 8)

Plan and findings: `docs/game_ui_fix_plan.md`. One commit per step.

- **Cells** (`8c216d8`): a cell is one flat rounded fill; the inner shadow, the top gradient and the shadow tokens are gone. A cell with no clue on its row or column is not built at all, so holes and dead cells show only the sky.
- **Line colours** (`2e6dabd`): `lib/core/theme/line_color_palette.dart` holds six flat hues (rows: blue, amber, purple; columns: teal, pink, orange) with a soft tint and an AA text tone each. `LineColors` gives every clue the colour of its own line; neighbouring clues always differ in hue or lightness. A cell takes its row tint plus a small bar of its column colour. Status is on the badge only: check, cross plus a shake, and a grey hidden tile with a dot of its line colour. A deuteranopia matrix render of the board was checked by eye: no two neighbouring clues read alike.
- **Sizing** (`ecc06fd`): `BoardSizing.cellFor` solves `available / max(rows + gutter, cols + gutter)`, clamps to 36..64 dp and snaps to the device pixel grid; the gap snaps too. A board die is drawn at exactly the cell size, radius and origin (`DiceWidget.tight`), so it fills its cell with no grey ring.
- **Top bar** (`ed215bd`): home and restart on the left, a title centred on the screen (its own layer, so the button widths do not shift it), and two fixed chips on the right. The hearts chip shows the heart and the count only, pops on change and keeps one width for one or two digits. The moves chip shows the number over MOVES with tabular figures and a count tween, turns amber at three moves and red at none, and draws a code-drawn infinity sign in the same box when the level has no limit. The old `_MovesPill` is deleted.
- **Bottom stack** (`1763ab7`): 16 dp from tray to boosters, 12 dp from boosters to the banner, tray dice at a 48 dp target, a flat accent fill on the selected slot instead of a lift, and Clear is hidden on a level with no decoys.

### Fixed while testing
- The hearts chip overflowed by 1 px with a two-digit count; it is 64 dp wide now.
- The section files in the working tree had been pretty-printed (one was 275 KB), which broke the byte and size tests. Regenerating with `tool/generate_levels.dart --sections 10` restored the compact files.

### Verified (phase 8)
- `flutter analyze` — No issues found.
- `flutter test` — 520 pass, including the new board matrix (3x3 to 7x7 at 360x640, 390x844, 430x932, 1.0x and 1.3x text), the sizing and snapping unit tests, the die-equals-cell test, the HUD chip tests and the new goldens.
- Device (`emulator-5554`, debug, 360x640 and 430x932): levels 5, 13 and 24 plus a 430-wide check. Flat cells, coloured clues, bigger centred board, exact die fit, fixed chips with the infinity sign, bigger tray dice and no dead Clear button all seen on the screen.
- Not checked on a physical phone; the tap flows are covered by tests only, because `adb shell input tap` does not register on this emulator.

## Tray slots stay visible (phase 8 follow-up)

- A face whose dice are all on the board keeps its slot in the tray: it shows a
  faded die and no count. The mapper no longer hides used-up stacks or faces
  that have no empty cell left. Nothing moves under the finger, and a placed
  die that comes back fills its slot again.
- The rule is written in `docs/game_rules.md`; `game_state_mapper_test.dart`
  covers a used-up slot and a face the board no longer needs.
- The hearts chip is 64 dp wide, so two digits no longer overflow by one pixel.

## Per-line colours removed (phase 8 follow-up)

- At the user's request the six line colours and the cell tints are gone. Cells
  are one plain grey again, a clue tile is navy (pending), green (matched) or
  red (past target), and the hidden tile is grey with a "?". `line_color_palette.dart`,
  `line_colors.dart` and their test are deleted; the board, clue and page
  goldens are regenerated.
- Kept from the pass: flat cells, only playable cells drawn, the sizing solver
  with the exact die fit, the top bar with fixed chips, the bottom spacing and
  the faded tray slots.

## Game screen match, step A1 (flat background and board panel)

- The game screen uses `FlatBackground` (`#E9EDF3`): no gradient, no circles.
- `BoardPanel` is a `#DCE3EC` slab, radius 28, no border, no shadow. It fills
  the space between the top bar and the tray and centres the board.
- Cells are one flat `#C9D2DE`; radius 22% of the cell, gap 12%.
- Home and the daily reward dialogs changed by 1 px on the die corners only,
  because the die radius follows the new cell radius token.

## Game screen match, step A2 (dice and clue tiles)

- Dice face `#FFFDF4`, pips navy `#161D33` at 19% of the die (radius 9.5%),
  red pip for 1. A locked die uses the same face and pips as a normal one; the
  white circle lock badge at the top-right tells them apart.
- Clue tiles: red `#E0463A` for every unmatched line (pending, under, over),
  green `#1F9D5B` with the white check badge when matched, grey `?` hidden.
  The cross badge and the navy pending tone are gone.

## Game screen match, step A3 (top bar, moves chip, hearts row)

- Top row: home and restart (cream squares, soft bottom edge), the title
  centred on the screen, and one wide navy `#161D33` moves chip
  (16% of the width by 11%, radius 28% of its height) with the number or the
  infinity sign and the caption MOVES.
- Hearts moved to their own row under the home button: a white pill with the
  red heart and only the count (or the infinity sign when hearts are null).

## Game screen match, step A4 (tray, boosters and banner)

- The tray is a flat panel with the board panel colour and radius, so its left
  and right edges line up with the board panel. Dice sit space-evenly and
  shrink a little when six no longer fit; the tap box stays at least 48 dp.
- All four boosters always show: Hint, Undo, Clear Decoys and Reveal. A
  booster above the player's level is dimmed and shows a grey "Lv12" / "Lv16"
  pill instead of a count; a tap shows "Unlocks at level N". Unlock levels live
  in `BoosterUnlockConfig` (1, 1, 12, 16) and are presentation only.
- The banner slot is full width, square and flush with the side and bottom
  edges, on white, for every screen.
- Gaps: 16 dp from the hearts row to the panel, 16 dp from the panel to the
  tray, 16 dp from the tray to the boosters, 12 dp above the banner.

## Game screen match, step A5 (tests and device check)

- New tests: `test/game/screen_match_test.dart` (no cross badge, locked die
  shares the normal face, board and tray share their edges) and
  `test/pages/booster_lock_test.dart` (Lv12 / Lv16 badges, "Unlocks at
  level 16" toast, no booster spent).
- Device pass on `emulator-5554` at its normal size: levels 1, 5, 9 and 24.
  Side-by-side images against the target are in `docs/reference/`.
- Remaining differences are listed in `docs/game_screen_match_plan.md`.

## Languages, step B1 (gen-l10n setup)

- `flutter_localizations`, `intl`, `flutter: generate: true`, `l10n.yaml`
  (arb-dir `lib/l10n`, template `app_en.arb`, class `AppLocalizations`,
  nullable getter off, output next to the ARB files).
- `MaterialApp.router` takes the delegates, the supported locales and
  `resolveAppLocale`: saved choice first, then an exact script match, then an
  exact country match (pt-BR and pt-PT stay apart), then the Chinese family,
  then the bare language, then English.
- `localeOverrideProvider` holds the player's choice; `context.l10n` is the
  shorthand for the current translations.

## Languages, step B2 (language catalog)

- `lib/l10n/language_catalog.dart`: 45 languages with the locale, the English
  name, the native name and the RTL flag. Native names are constants.

## Languages, step B3 (strings in the ARB files)

- Every user-visible string in `lib/features` and `lib/shared_widgets` now comes
  from `lib/l10n/app_en.arb` through `context.l10n`; the debug dev gallery is
  the only allow-listed English screen.
- Mock data holds enums and numbers, not sentences: shop products carry a
  `ShopItemCopy`, boosters carry `BoosterKind`, and refusals are translated
  from `RejectReason` in the presentation layer.
- `docs/translation_glossary.md` fixes one word per term.
- `tool/check_l10n.dart` and `test/l10n/check_l10n_test.dart` fail on a
  leftover literal, a changed placeholder or a plural without "other".

## Die lift and recessed wells (Part C)

- Plan: `docs/die_lift_and_wells_plan.md`.
- Empty cells and cells under a die are shallow wells: a navy-grey inner
  shadow on the top left, a thin white highlight on the bottom right. One
  picture per cell size and floor colour is recorded once and reused
  (`CellWellSprites`), so no cell builds a gradient every frame.
- A die keeps an even rim of well floor (3.5% of the cell per side) and draws
  a beige side that thickens as it lifts. `DieLift` holds every number.
- `LiftedDie` rises 22% of its size, grows 12%, and leaves a cached radial
  shadow on the surface. Its controller is made on the first lift only, so a
  board of resting dice owns none.
- A tapped tray or board die lifts instead of showing the old blue accent
  fill; the count badge stays put. Undo, restart and a cancelled drag put it
  down.
- A pan on a tray die or a board die carries one floating die; `BoardGeometry`
  reports the cell rects, the hovered well shows the valid or invalid tint,
  and the drop places, moves or returns the die to its tray stack.
- Comparison images: `docs/reference/compare_wells.png` and
  `compare_tray_lift.png`, made by `tool/lift_visual_check.dart`.
- Debug: "Die lift lab" in `/dev/ui-gallery` has a lift slider.

## Part A — rules, engine and level data

- **Plan**: `docs/features_and_generation_plan.md`.
- **Engine** (`6400482`): `replaceDie` puts a tray or board die on an occupied normal cell and sends the old die back to the tray as one atomic move (one undo step, `RuleSet.replaceCostsMoves`). A locked or hint die rejects it. `hint` is a new fixed die kind; `placeHint` solves the live board with locked and hint dice fixed, picks the solution that displaces the fewest player dice, returns a displaced player die to the tray and costs no move. A hint or a Clear Decoys use clears the undo history; the first Clear Decoys per attempt is free (`DecoysCleared.usedFreeAllowance`). The hint inventory count is no longer read by the HUD.
- **Schema v3** (`a5d02e4`): `tier` on every level, `moveLimit` explicit (`null` for levels 1-10), `decoy` on a tray stack, `schemaVersion 3`. 100 sections `section_001.json` to `section_100.json`, 100 levels each, 58 KB average, none over 61 KB. `AssetLevelRepository` lazy-loads and caches a section, `levelCount` is 10000 and level 10001 returns `LevelsExhausted`; `levelFor` clamps. `SectionFeatureConfig` lists section 1: limited moves 11, decoys 11, chest 11, clear decoys 12, reveal 16; sections 2 to 100 are empty on purpose. How to add a feature is in the file. The lab prints tier, locked, decoy and hidden counts.
- **Generator** (`ddbedf4`): `SectionDifficultyMix` builds the order of a section from a seeded walk: 45 easy, 40 medium, 15 hard; levels 1-10 easy, 11-30 never hard, first level of a section easy, no adjacent hard, no run of more than three non-easy. The first shuffle attempt failed all 400 tries on every section (55% non-easy cannot avoid a run of four), so the order is constructed instead. `TierSpec` holds the final numbers. Decoys are proven unusable by a solver search; levels 11 and 12 always carry one; hidden clues start at 16. Generating all 100 sections takes 2.8 s and is byte-identical on a second run.
- **Tests** (`6a5bcf5`): `test/levels/levels_v3_test.dart` (18 tests over all 10000 levels) and `test/levels/generation_rules_test.dart` (23 focused tests). Old curve, scorer, generator, sweep, section and table tests deleted.
- **Verified**: `flutter analyze` clean, full suite green (516 tests), page goldens regenerated and read (game level 1, 2 and 5, win, lose, daily reward, home, shop, settings). Adb taps still do not register on the emulator, so the levels are checked by the tests and the lab, not by playing them.
- **Size and time**: `assets/levels` is 5.90 MB (100 sections, average 58.9 KB, largest 59.4 KB). A release APK at `6400482` is 57,437,819 bytes and now 57,930,235 bytes, so the level data adds 492 KB to the APK. All 100 sections generate in 2.8 s, a section parses in 0.7 ms on average.
- **Device pass**: level 11 on `emulator-5554` shows 13 moves, a four-stack tray with a decoy and the Lv12 Clear Decoys badge; the lab shows tier, locked, decoy and hidden counts for level 1. Screenshots in `docs/reference/part_a_level_11.png` and `part_a_level_lab.png`.
- **Found, not fixed**: a cold deep link to a level above 100 shows the fallback sample level for the first call, because only section 1 is preloaded. Normal play preloads ahead, so the player does not see it. Part A does not ask for a loading gate, so this stays as it is.

## Part B — gameplay features, screens and languages

- **Hint UI**: a hint now leaves a gold ring on the cell it points at
  (`GameSessionState.hintCell` was never set before, so the ring never
  showed). The ring clears on the next player action. The toast says
  "Hint placed". After the free hint of a level is spent, the Hint booster
  opens `showHintAdDialog` ("Free hint used" / Watch ad / Not now); the ad
  hands over one hint at once, and the dialog explains that the ad layer is
  still a mock.
- **Free booster chips**: the free first hint and the free first Clear Decoys
  draw a green dot on their booster tile and are tappable at count 0, so the
  "no boosters left" dialog no longer appears while a free use is waiting.
- **Finish animation**: `DiceFinishPop` makes every die hop once when the
  level is won, before the result dialog opens. `reduceMotion` skips it.
- **Win reward fixed**: coins and the level unlock are now given on the win
  itself, not on the "Next level" button, so leaving through Home keeps both.
  One win opens one dialog (`_winInProgress`).
- **Tray ghost**: the tray slot a dragged die came from shows an empty well
  while the finger carries the die, so the tray does not look full.
- **Daily reward**: the splash asks home to offer the daily calendar once per
  launch (`dailyRewardOfferProvider`), so the player never misses the reward
  behind the red dot. A test that opens a page directly never sees it.
- **Languages**:
  - `lib/features/settings/presentation/widgets/language_sheet.dart`: the
    picker, one row per language with the native name first and the English
    name under it, a check on the current one, and "Device language" at the
    top. Settings has a Language row that shows the current choice.
  - `tool/translate_l10n.dart` fills `lib/l10n/app_<locale>.arb` for every
    language of the catalog from `app_en.arb`. Placeholders and digits are
    swapped for `ZXQnQZX` tokens first, so no translation can break them.
  - `fontFamilyFallback` in `AppTextStyles` lists the system fonts for the
    non-Latin scripts; the bundled Fredoka and Lilita One cover Latin only.
  - New arrow: `AppIconType.language` with a code-drawn globe.
  - The choice lives in memory for this run. Saving it needs a storage
    package the project does not have, so it is not saved yet.

### Verified (Part B)

- `flutter analyze` — No issues found.
- `flutter test` — 523 pass (7 new: the language picker in two languages, the
  four translation file checks, the language sheet golden).
- Goldens regenerated and read: settings (new Language row), language sheet,
  game level 2 and 5 (green free dot), win dialog (dialog fully open after the
  finish hop), lose dialog, home.
- Emulator (`emulator-5554`, debug): the app ran with
  `FORCE_LOCALE=ru` and showed Settings fully in Russian, including
  "Язык / Русский" — so the system font fallback draws Cyrillic.
  `docs/reference/part_b_settings_ru.png`.
- Not checked on a phone, and no screen was tapped by hand: `adb shell input
  tap` still does not register on this emulator, so the picker flow is covered
  by the tests above.

### Languages shipped (24) and pending

Shipped: en, es, pt, pt-BR, pt-PT, fr, de, it, nl, ru, uk, pl, cs, sk, hu, ro,
bg, el, tr, sv, nb, da, fi, hr, sr, ca, hi.

Pending: ar, fa, he, ur, hi is done, gu, bn, mr, ta, te, zh-Hans, zh-Hant, ja,
ko, id, ms, vi, th, fil. They need one more run of
`dart run tool/translate_l10n.dart`: the public endpoint used for the first 24
throttled this machine halfway and answers 302 now. A file that exists is
skipped, so the run continues where it stopped. The picker only offers a
language once its file exists, so nothing half-translated is shown.

Serbian kept 41 values in English because the round trip lost their
placeholders; the tool put them back to English on purpose.

## Part B audit, gaps and level load fix

### What changed

- **Audit**: `docs/part_b_audit.md` lists all 10 Part B items before the fix.
  Row 1 was DONE; rows 2, 3, 5 and 9 were PARTIAL; rows 4, 6, 7, 8 and 10
  were MISSING.
- **Level load**: `AssetLevelRepository.levelLookup` awaits the section file;
  `GameController.start` awaits it and leaves `game` null so the game page
  shows `GameLoader`. The sample level is used only for a missing or corrupt
  section and a `WARNING:` line is logged. `loadSection` now shares one
  pending future per section.
- **Banner**: `BannerHost` sits in the `MaterialApp.router` builder in a
  `Column` under the navigator, flush with the bottom (bottom inset only),
  collapses to 0 when ads are off and hides on `/splash`. The per-page
  `BannerSlot` and `showBanner` flag are gone.
- **Clear Decoys tutorial**: level 12 dims the screen and puts the spotlight
  on the Clear Decoys button. Only a tap on the spotlight works; it uses the
  booster free of charge and marks `clearDecoysTutorialSeen`. A restart
  before the use shows it again.
- **NEW chips**: `NewFeatureChip` under the hearts row, up to two, newest
  unlock first, from `SectionFeatureConfig.newAt` only. Clear Decoys and
  Reveal booster buttons show a yellow NEW capsule on the same levels.
- **Completed screen**: `/level-complete/:level` replaces the win dialog.
  Level number, "Completed", flat confetti, three tilted dice (level dice or
  3, 5, 6) with one controller, chest card from `ChestRewards` (levels 11 to
  20 fill the first bar, chests at 20, 30, ...), open animation then
  `RewardDialog`, Continue, underlined Home, system back goes Home. Level
  10000 shows "All levels completed" and no Continue.
- **Haptics**: `UiFeedback` gained `selectionClick`, `lightImpact`,
  `mediumImpact`, `heavyImpact`; `HapticUiFeedback` uses the platform
  `HapticFeedback` only while the Settings switch is on. The finish hop gives
  a light tick per die (every other above 12 dice) and a heavy bump on the
  last; reduce motion gives one heavy bump.
- **Daily rewards**: `DailyRewardTable` has day 1 50 coins, day 2 1 Undo,
  day 3 100 coins, day 4 1 Clear Decoys, day 5 150 coins, day 6 1 Reveal,
  day 7 300 coins plus 1 chest. Claiming credits the mock player state first.
  The splash auto-open was left as it was.
- **Translations**: the Google endpoint answered HTTP 429, so the 16 new keys
  were filled with the English value in the 24 shipped ARBs and listed in
  `docs/translation_status.md`.

### Verified

- `flutter analyze` — No issues found.
- `flutter test` — 567 pass (44 more than the Part B end).
- `flutter test integration_test -d emulator-5554`
  `--dart-define=INITIAL_ROUTE=/home` — 4 pass: solve level 1 and Continue to
  level 2; drag a tray die to a cell and back; replace on an occupied cell;
  level 12 tutorial blocks Hint and ends on its spot.
- Goldens regenerated and read: home, shop, settings, language sheet, daily
  reward, lose dialog, game level 2 and 5, new `level_complete`.
- Device screenshots (`flutter drive`, `test_driver/integration_test.dart`,
  `integration_test/screenshots_test.dart`):
  `docs/reference/part_b_complete_5.png`, `part_b_complete_19.png`,
  `part_b_complete_20.png`, `part_b_game_11_chips.png`,
  `part_b_game_12_tutorial.png`, `part_b_game_16_chip.png`.
- Not verified by hand on a real phone: real haptics feel, real AdMob banner,
  real keyboard/gesture navigation, and the 16 new keys in the 24 languages.

### Daily reward auto-open note

The splash still sets `dailyRewardOfferProvider`, so Home opens the daily
reward dialog once per real launch. This was not changed.

## Persistent data layer (steps 0 to 8)

Commits:

- `feat(storage): json store and player profile`
- `feat(economy): atomic coin and booster transactions`
- `feat(hearts): 30 minute refill with clock rollback guard`
- `feat(rewards): real daily reward calendar`
- `feat(game): save and resume, persistent settings and language`
- `refactor: remove replaced mocks`

Packages: `path_provider`, `clock`.

Decisions not in the prompt:

- `BoosterKind` lives in `lib/features/profile/domain/booster_kind.dart`; the
  hint inventory is retired (the profile stores undo, clearDecoys, reveal).
- Level start: levels 1 to 10 always; level 11 and up needs one heart or
  unlimited hearts. A saved game of the level resumes without a heart.
- A win pays `LevelScore.coins(stars)` (20 + 20 per star) only the first time
  the level is completed; the grant id is `win-<level>`. Chest grants use
  `chest-<level>`, the daily reward uses `daily-yyyy-MM-dd`; the last 20 grant
  ids are kept in the profile.
- `FileJsonStore.write` writes `.tmp` and flushes first, then copies the old
  `name.json` to `name.bak`, deletes the main file and renames `.tmp` to
  `name.json`. A failed write never touches the main file or its backup.
- A corrupt file is renamed `name.corrupt.<ms>`; at most 3 are kept.
- A newer profile `schemaVersion` is loaded safely: `schemaVersion` and unknown
  top-level keys are kept in `PlayerProfile.extras` and written back.
- The lose dialog's "+3 moves (ad)" button keeps its old toast; no +3 moves
  rule exists, so no heart refund was added. Retry after a loss costs no heart.
- `GameToastQueue` now dispatches directly instead of chaining futures, so a
  toast left over from an earlier test cannot block the next test.
- New keys `toastProgressReset`, `toastNotEnoughCoins`, `noHeartsReady` fall
  back to English in every ARB; the translator was tried once and stopped
  after 180 s.

Known limits:

- Moving the device clock forward cannot be blocked offline; a server clock
  would be needed.
- No cloud save: data lives only in `<documents>/dicedoku/`.
- Undo history is not restored when a game resumes; Undo starts empty.

Verification:

- `flutter analyze` — No issues found (lib, test, integration_test).
- `flutter test` — 701 pass (124 new test cases in new files, plus updated
  existing suites).
- `flutter test integration_test/persistence_flow_test.dart` on
  `emulator-5554` — 4 pass: win level 1 and coins survive a restart; level 12
  in progress resumes; a lost heart stays lost; language and music survive.
- `flutter test integration_test/app_flow_test.dart` on `emulator-5554` —
  4 pass (existing flows, now on a temp file store).
- `flutter drive ... integration_test/save_lab_screens_test.dart` on
  `emulator-5554` — 8 screenshots in `docs/reference/save_*.png`, each read:
  hearts 3/5 with countdown on Home; 0/5 with level 11 opens the dialog and
  the countdown ticks; last seen -31 min grants one heart (4/5); the daily red
  dot disappears after claiming; 250 coins persist after a restart.
- Goldens regenerated and read: home, shop coins, game level 2 and 5, lose
  dialog, daily reward dialog.
- `dart run tool/check_l10n.dart` — passed.
- Remaining MOCK markers: shop catalog, ads (`rewarded_ad_seam.dart`,
  `banner_slot.dart`); the replaced player, settings and daily reward mocks
  are deleted.

## Phase 13 — audio system (step 0)

- Added `audioplayers` 6.8.1 and read its source for the API and limits.
- Wrote `docs/audio_plan.md`, `docs/audio_events.md`, `docs/sound_choices.md`.
- **Step 1 audio engine**: `lib/core/audio/` config, role registries, `SoundPlayer` seam with `audioplayers` adapter, `SfxPool` (round-robin, rate limit, never throws), two-player `MusicController` (cross-fade, loop, duck/unduck, fade-out, pause/resume), `AudioService` + `AppAudioService` (preload, settings, lifecycle, suspend/resume, jingle duck and timeout, degraded mode), providers and `AppAssets.sfxAlternates`. Added `fake_async` as a dev dependency for fake-clock tests. 39 audio tests pass.
- **Step 2 music director**: `music_director.dart` with pure `trackForLocation` and `MusicNavigatorObserver`; router accepts observers; `main.dart` wires the real `AppAudioService`, settings listener, lifecycle handler and observer; splash `_preload` now preloads audio. Director and route tests pass.
- **Step 3 game events**: `GameEvents`/`NoopGameEvents` and `AppGameEvents` (with `gameEventsProvider`) map every event from the table to one sound and one haptic; `AudioUiFeedback` composes the existing haptics delegate (`HapticUiFeedback`) and adds SFX, with `toggle({bool? on})` silent when switching off; `HapticUiFeedback` now gives tap/success/error/pop/toggle real platform haptics; `ClueMatchDetector` is pure. Wired `GameController`, `game_page.dart` (finish hop and lose move behind events), hearts ticker refill announcement, daily reward/chest reward events, hint ad suspend wrapper, `main.dart` `AudioUiFeedback`. Added `heartLostDelay` and `debugAdDuration` use. Event, feedback, clue and heart-refill tests pass (106 tests incl. finish haptics and game flow).
- **Step 4 credits and alternates**: registered `assets/audio/sfx_alternates/` in `pubspec.yaml`; added `test/audio/credits_test.dart` (fails when any `MusicTrack` asset is missing from `assets/credits/CREDITS.md`; checks required SunixMuz attribution) and `test/audio/audio_assets_test.dart` (all 18 roles × main/alt1/alt2 on disk and loadable from the bundle, choices cover every role, chosen path follows `sfxChoices`). 114 audio/asset tests pass. Release APK: 61,076,573 bytes without alternates, 62,143,473 bytes with alternates (+1,066,900 bytes).
- **Step 5 Sound lab**: debug route `/dev/sound-lab` (`AppRoutes.soundLabPath`, `soundLab`) and a Sound lab button in `/dev/ui-gallery`. `SoundLabPage` has Music/SFX switches bound to settings, a Simulate degraded switch, music Play / Next track (cross-fade) / Stop / Jump 2s before end, a button per jingle with its preloaded length, and for each of the 18 SFX roles a Main / alt1 / alt2 button showing asset size; a tap auditions the file through one preview `SoundPlayer` from `soundPlayerFactoryProvider` and picks it for the copy-ready `sfx_choices.dart` text box. New `AudioService.jingleDurations` and `AudioService.jumpMusicNearEnd` (implemented by `AppAudioService` and `MusicController.jumpNearEnd`; no-ops on `NoopAudioService`). Loop gap readout: the lab only offers Jump 2s before end; the player does not report loop gap time. `test/audio/sound_lab_test.dart` (4 widget tests with `FakeAudioService`) and a `MusicController.jumpNearEnd` unit test pass.
- **Step 6 tests and device audio check**: added `test/audio/wiring_test.dart` (GameButton tap SFX, switch on/off SFX, die lift/drop/clue/reject events from the controller, hint ad audio suspend/resume, level finish event). Added `integration_test/audio_flow_test.dart` and an optional `overrides` parameter on `pumpApp`; it uses the same real audio overrides as `main.dart`. On `emulator-5554` (debug build) both tests pass: splash preload was 1,439 ms in the run (1,689 ms in an earlier run), audio stayed healthy (`degraded=false`, reason null) through SFX, music cross-fade, jingle, jump near end and Sound lab audition. The device run found one real bug: `AppAudioService._stopSfxAndJingles` iterated `_pools` while `dispose` could clear it, throwing `ConcurrentModificationError`; it now iterates snapshots, with a regression test. `flutter analyze` clean; full `flutter test` 820 pass.
- **Step 7 device check**: `integration_test/sound_lab_screens_test.dart` captured `docs/reference/audio_sound_lab_top.png`, `audio_sound_lab_sfx.png` and `audio_sound_lab_choices.png` on `emulator-5554`; all three were read and show no overflow. `test_driver/integration_test.dart` now saves `audio_*` screenshots straight into `docs/reference/`. Preload time on the emulator: 1,439 ms and 1,689 ms in two runs. Loop gap: a temporary probe (deleted) looped `win_jingle.mp3` (duration 1,593 ms) with the Android `mediaPlayer` and sampled `getCurrentPosition`; wrap-to-wrap time was 1,687 / 1,667 / 1,682 ms (average 1,679 ms), so the loop gap was about 75 to 94 ms (about 86 ms average) with about 20 ms polling resolution. The emulator has no audio output to inspect, so no sound was heard; the real music loop is not separately measured.

## Phase 14 — Lottie animation layer

- **Step 0 plan** (`docs/lottie_plan.md`, `docs/lottie_assets.md`): read lottie
  3.7.0 source. Parsing runs on the UI thread unless `backgroundLoading: true`
  (uses `compute`); repeat/animate/reverse are ignored with a custom controller;
  `RenderCache` is opt-in and not used; ambient `TickerMode` mutes the ticker;
  warnings exist for expressions, matte/blend types, text range units, old
  bodymovin and >4 images. `row_assets/` has no Lottie JSON at all, so all seven
  roles start on their code-drawn fallbacks.
- **Step 1 assets and validator**: no Lottie JSON in `row_assets/`, so zero files ship and all roles keep their fallbacks. Added `AppAssets.lottie` paths, `LottieRole` table, pure Dart `tool/check_lottie.dart` (prints a table, rules for JSON, keys, size, images, duration cap, fps, expressions, 3D layers), validator and credits tests, and the Lottie section in `CREDITS.md`. `flutter test test/lottie test/app_assets_test.dart`: 22 pass; `dart run tool/check_lottie.dart`: no files, exit 0.
- **Step 2 widget and cache**: `LottieCache` (memoized per role, one warning per failed role, never throws, `backgroundLoading: true` so parsing is off the UI thread), `LottiePolicy` (max 2 playing, plain object behind a provider so `dispose` can release safely), `GameLottie` (fallback for null/forced/>150 ms, own controller capped by role, once/loop, `onCompleted` once or on the next microtask, safety timer, reduce motion static frames, TickerMode and lifecycle pause, `RepaintBoundary` + `IgnorePointer` + `ExcludeSemantics`). 53 tests in `test/lottie` pass; analyze clean.
- **Step 3a confetti and sparkles**: `LevelCompletePage` overlays `GameLottie(confettiBurst)` full width at the top above content (fallback `ConfettiLayer`) and `GameLottie(sparkles)` behind the three dice (fallback `_SparklesPainter`). Game page preloads `confetti_burst` and `chest_open` on open. Integration tests pass with the file and with fallback.
- **Step 3b chest open**: the chest card uses `GameLottie(chest_open)`: first frame as idle chest, one-shot on "Tap to open", reward opens from `onCompleted`; a missing/forced fallback runs the old code-drawn `ChestArt` + 420 ms `_open` animation and timing. Double tap cannot open twice. If the 2-slot limit is full (fast tap while confetti still runs), the chest completes at once without an animation, per policy. Tests pass with file and fallback.
- **Step 3c reward coins**: `RewardDialog` takes `coinBurst`; when true, `GameLottie(coins_burst)` plays once behind the reward icon in a 160x160 box centred on the 88 px icon (layout unchanged, empty fallback = reserved slot). Chest and daily coin rewards pass it; non-coin rewards do not. Game page preloads `coins_burst` and `heart_break` (level >= 11) and again on level change. Tests pass for coin/non-coin, file/fallback/reduce motion, chest and daily flows.
- **Step 3d heart break and refill**: `LoseDialog` takes `heartLost` (from `loseHeart()` result and level >= 11) and plays `heart_break` once over the hearts area, keeping the existing `HeartIndicator.breakHeart()`; `_LiveNoHeartsDialog` preloads `heart_refill` and plays it once on each heart arrival while open (ad, coins, timer) in a fresh GameLottie keyed by arrival count. Tests cover loss with/without heart lost, file/fallback, ad and timer arrivals.
- **Step 3e tutorial hand**: `TutorialHandPointer` (in `tutorial_overlay.dart`) loops `tutorial_hand` at the spotlight target with the code-drawn `_BobbingHand` as fallback; used by `TutorialOverlay` and `ClearDecoysTutorial`. Input blocking unchanged (pointer ignores pointers, dim layer and Clear Decoys target stay). Game page preloads `tutorial_hand` right before either tutorial shows. Tests cover loop, fallback, reduce motion, position, blocking, level 1 and level 12 tutorials.
- **Step 4 Lottie lab**: debug-only `/dev/lottie-lab` (linked from `/dev/ui-gallery`): 7 role cards with status (shipped file / fallback in use), size, duration, fps, mode/cap, checker/dark/light preview, Play/Pause, Loop switch, frame-step slider (stops and scrubs the controller), force fallback switch, reduce motion switch (real setting), background toggle, live playing count from `LottiePolicy` (previews share the 2-slot limit). 3 widget tests pass with zero files and with a fake cache.
- **Step 5 tests**: no Lottie file ships, so no shipped-file goldens were added (stated as required). `test/lottie/lottie_role_test.dart` covers all 7 roles, unique `AppAssets.lottie` paths, modes/caps and optional flag (`test/lottie` now 88 tests). Split the lab preview into `lib/features/dev_gallery/lottie_lab_preview.dart` (`lottie_lab_page.dart` 191 lines, preview 248 lines) and removed the unused import. Full `flutter analyze`: no issues. Full `flutter test`: 909 pass; `test/pages/goldens/level_complete.png` changed (the ConfettiLayer fallback and sparkles now draw over the completed screen) and was regenerated with `--update-goldens` and viewed: confetti dots bar under the title, dice parade with sparkle marks, chest card and buttons unchanged, no overflow. Added `integration_test/lottie_flow_test.dart` and passed on `emulator-5554` twice (2 tests each): normal run and `--dart-define=FORCE_LOTTIE_FALLBACK=true`; both log the missing-asset fallback for the roles, show `tutorial-hand` fallback at level 1, `level-complete-confetti` + ConfettiLayer on level 1 completion, and level 20 chest via real taps (profile set to level 19, win by taps, chest tap → 'Chest reward' '+120' → Got it → coins +120, pendingChests 0, chestsOpened 1).
- **Step 6 performance**: temporary `lib/perf_probe.dart` and `integration_test/lottie_perf_probe_test.dart` (both deleted) ran profile mode on `emulator-5554` twice: normal and `FORCE_LOTTIE_FALLBACK=true`. No Lottie file ships, so the with-file column is not applicable; both runs measure the fallback path. 64-frame windows: completed+confetti+sparkles build ~0.6-0.7 ms, raster median ~16.2 ms, ~41-43 fps (totalSpan); reward dialog with coins build ~0.7 ms, raster ~16.2-16.4 ms, ~41 fps; tutorial pointer build ~0.55 ms, raster ~16.3 ms, ~40-41 fps. Chest opening fallback + dialog produced 45-46 frames then idle (build ~0.66 ms, raster median ~5-7 ms); lose dialog heart break produced 14-15 frames then idle. No file to recommend replacing; emulator GPU is translated, real-phone numbers still needed. Wrote `docs/lottie_performance.md`.

## Phase 15 — real ads (AdMob), consent and "+3 moves"

- **Step 0 (done)** — `docs/ads_plan.md` and `docs/ads_setup_for_owner.md`; packages `google_mobile_ads` 9.3.0 and `app_tracking_transparency` 2.0.7. Found limits: Flutter >= 3.38.1, Dart >= 3.10, Android compileSdk 36 / minSdk 24, iOS 12+ (project 13), UMP 4.0.0 Android / 3.1.0 iOS, `AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize` deprecated in 9.3.0 (uses `getLargeAnchoredAdaptiveBannerAdSize`). Current sample IDs taken from official test-ads docs.
- **Step 1 (done)** — `lib/core/ads/` core layer: `AdsMode` (fake/test/live, debug->test, release->live), per-platform IDs, `ConsentService`/`UmpConsentService` (the only UMP file), `AdSdk`/`GoogleAdSdk` (the only plugin file outside the banner), `AdsGate` + runtime, startup with consent -> iOS ATT -> init -> request config (max G, age unrestricted, test devices) -> preload, 2 s timeouts, one retry on resume. Android: manifest `APPLICATION_ID` placeholder fed from git-ignored `local.properties` `admobAppId`, sample default; compileSdk >= 36, minSdk >= 24. iOS: `GADApplicationIdentifier` from xcconfig (`AdMob.local.xcconfig` git-ignored, sample default), official SKAdNetworkItems, `NSUserTrackingUsageDescription`; unbuilt on Windows. Settings shows "Privacy settings" only when UMP requires it. New l10n keys `settingsPrivacyOptions`, `adLoading`, `toastAdNotAvailable` use English fallback in all ARBs (listed in `docs/translation_status.md`). Verified: `flutter analyze` clean, settings and l10n tests pass.
- **Step 2 (done)** — `RewardedAdService` with enum placements replaces the old seam. `AdmobRewardedAdService`: one ad at a time, preload, stale after 55 min, `AdRetry` backoff 2/4/8...60 s and reset on success, retries stopped in background and resumed in foreground, true only after `onUserEarnedReward`, false on early close/failure/timeout/cancel/no consent, double taps blocked, audio suspend/resume in every outcome, cancellable non-dismissable "Loading ad..." overlay (max 10 s). Hint, booster (+1 with `ad-boost-<type>-<millis>` grant) and heart (+1 with `ad-heart-<millis>` grant, idempotent) wired; false shows "Ad not available, try again later". Verified: analyze clean; home, economy and heart Lottie widget tests pass.
- **Step 3 (done)** — `AdaptiveBannerView` in `lib/shared_widgets/ads/adaptive_banner_view.dart` creates one banner via `AdSdk`, loads it, exposes `buildView()`, disposes on host removal, and retries failed loads with `AdRetry` while keeping the reserved white box. `banner_slot.dart` now reads `AdsGate` and the startup adaptive size. Fake mode keeps the old 60 px debug placeholder. Added widget test: same host and same banner view state across `/home`, `/game/1`, `/level-complete`; one `createBanner` and one `load`; reserved height stays 58 px before and after load. The SDK handles background refresh itself (confirmed in `docs/ads_plan.md`). Verified: banner tests pass.
- **Step 4 (done)** — `LevelCompletePage` Continue, Home and system back now go through one guarded `_leave` path: heart check for Continue first (NoHeartsDialog stays ad-free), then `shouldShowInterstitial`, then `InterstitialService.show()` (audio suspend/resume in the service), then record counters and navigate once. If the ad is not ready, the page preloads and navigates at once. Profile gains interstitial fields in JSON (`lastInterstitialUtc`, `completedSinceInterstitial`, `interstitialsToday`, `interstitialsDate`), `completeLevel` bumps completed count, `ProfileController.recordInterstitial` resets the count and bumps the daily count, and flushes. Added 19 pure policy tests (all boundaries) and 6 widget tests (Continue, Home, not-ready preload, adsRemoved, NoHearts path, double tap). Verified: all 25 new tests, level-complete tests and economy tests pass; analyze clean.
- **Step 5 (done)** — `GameState.bonusMoves` (serialized, default 0), `movesLeft = limit - movesUsed + bonusMoves`, `GameEngine.addMoves` (lost limited state -> MovesAdded, history barrier), `GameController.useExtraMoves` with `attemptId`/`extraMovesUsed` persisted in the saved game, `HeartsController.refundHeart` with idempotent grant id and cap, LoseDialog async `onWatchAd` that closes only on true and hides the option on levels 1-10 or after use; `debugExpendMoves` now skips occupied cells. Docs updated. Added 7 engine tests and 5 widget flow tests. Verified: 12 new tests, game flow, audio wiring and in-progress store tests pass; analyze clean.
- **Step 6 (done)** — profile schema bumped to 2. `PlayerProfile.adsRemoved` (bool, default false, JSON `adsRemoved`); interstitial counters already stored in Step 4 (`lastInterstitialUtc`, `completedSinceInterstitial`, `interstitialsToday`, `interstitialsDate`). `ProfileMigrations` adds `_v1ToV2` with defaults and keeps unknown keys; `test/fixtures/profile_v1.json` tests v1 -> v2 (plus unknown keys and v0 -> v2); newer-version tests use schema 3. `adsRemovedProvider` now reads the profile, so AdsGate and banner collapse follow the flag. `docs/save_schema.md` updated. Verified: analyze clean; profile and save-lab tests pass.
- **Step 7 (done)** — New tests: `test/ads/ads_mode_test.dart` (20), `ads_gate_test.dart` (26), `ad_retry_test.dart` (7), `startup_test.dart` (17), `rewarded_service_test.dart` (20), `interstitial_service_test.dart` (16), plus earlier policy (19), extra moves engine (7) and widget flows (10), privacy row (4), banner (2) and profile (3). Full `flutter test` reached 1062 tests; the only two failures were Lottie heart-refill timing after the restored 200 ms fake ad and were fixed (pump timing); focused re-run passes. `integration_test/ads_flow_test.dart`: fake-mode emulator flow passed (`+1`), extra moves restored 3 moves, refunded the heart once, survived kill/restore; real-SDK smoke test on emulator-5554 passed: `initialized=true adsAllowed=true interstitial=loaded rewarded=loaded` and one adaptive banner view across home and game (cold init needed the documented one resume retry). Fixed rewarded load discarding a late ad when the app went to background (found by tests). `flutter analyze` clean.
- **Step 8 (done)** — Emulator fake flow (`+1`) and real-SDK smoke (`+1`, `initialized=true adsAllowed=true`, sample interstitial/rewarded loaded, one banner across routes) passed. Test-mode screenshots: `docs/reference/ads_{home,game,lose,interstitial,rewarded,release_test,live_no_ids}.png`. Release live without IDs: 68,274,413 bytes (65.1 MiB) vs pre-ads 61,076,573 bytes (+6.9 MiB); starts, no crash, logs missing banner/interstitial/rewarded IDs, no ad shown. Fixed startup crash in release from R8 removing `WorkDatabase_Impl` constructor (`android/app/proguard-rules.pro`). Test-mode release APK at `build/app/outputs/flutter-apk/disedoku-test-ads-release.apk` shows the sample banner. `android/gradle.properties` restored. Details in `docs/ads_device_check.md`.

## Phase 16 — real in-app purchases (done)

- **Steps 131-136 (done)** — `docs/purchases_plan.md` and `docs/purchases_setup_for_owner.md`; added `in_app_purchase 3.3.2` (Android plugin 0.5.5 with Billing 9.1.0, StoreKit plugin 0.4.17+1, StoreKit 2 default). Six products in one catalog, store price labels only; fake store for debug/tests, release always store mode. Profile schema v3 with processed purchase IDs (last 200), entitlements and purchase count; v2 -> v3 migration and fixture. `PurchaseService` subscribes at startup, verifies, grants in one atomic profile update, flushes before complete/consume, skips grant for already processed IDs, handles pending/cancel/error/restore/redelivery and unknown products; one buy lock with timeout. Remove ads updates `adsRemoved`/AdsGate live; unlimited hearts freezes the refill timer and stacks. Shop with real prices, loading/pending/owned/unavailable states and Restore in Shop and Settings; Home Remove Ads deep link and NoHearts Unlimited hearts button; debug `/dev/purchase-lab`.
- **Step 137 tests (done)** — `flutter analyze`: No issues found. Full `flutter test`: 1176 pass. 126 new tests: 107 in `test/purchases/` (catalog 21, fake gateway 20, service 35, shop controller 8, widget flows 21, lab 2), 6 profile schema/migration tests, 4 heart-rules unlimited tests, 2 shop page tests and 7 integration tests (`integration_test/purchases_flow_test.dart`). One widget test failed on pending toast timers and three restore tests failed because the remove_ads grant toast is queued before the restore-result toast; tests now flush toasts or wait for the queued result. `integration_test/purchases_flow_test.dart` fake mode on `emulator-5554`: 6/6 flows passed (coins reward + restart, remove ads banner/Home, unlimited hearts loss, startup delivery, duplicate delivery, cancel/error). Real-store smoke mode on the emulator passed with the honest log `REAL_STORE_SMOKE mode=store available=false unavailable=true products= notFound= reason=Store is not available`; no Play account or Play-installed app is available there.
- **Step 137 device check (done)** — Release APK built with `flutter build apk --release --dart-define=PURCHASE_MODE=store`: 69,161,432 bytes (65.9 MiB), +887,019 bytes (+0.85 MiB) over the ads release baseline 68,274,413 bytes. Installed and launched cleanly (`PID=10907`, no `FATAL EXCEPTION`/`AndroidRuntime` crash; no new R8 rule needed). Merged manifest has `com.android.vending.BILLING`; compileSdk >= 36, minSdk >= 24, Java/Kotlin 17. `android/gradle.properties` restored and unchanged. Temporary screenshot driver captured 9 fake-store images in `docs/reference/` on `emulator-5554` without changing display settings: shop coins/boosters/special tabs, reward dialog, Home before/after remove ads, store unavailable, pending state and purchase lab; all were viewed. The temporary driver and decoder were deleted. Details, iOS Xcode/App Store instructions and limits in `docs/purchases_device_check.md`. iOS build and real store purchases/restores are not verified on this Windows machine/sideloaded emulator; receipt validation is local only.

## Phase 17 — level map

- 138. **Plan and docs (done)** — `docs/level_map_plan.md` and `docs/map_themes.md` define the geometry, 100 themes, lazy chunk list, tests and performance rules.
- 139. **Geometry and chunks (done)** — pure geometry with tests, `/levels` reverse lazy chunk list, `MapChunk` background/path/nodes, header section title and progress pill, go-to-current button, music route `/levels`.
- 140. **100 section themes (done)** — 10 base themes, 36-degree hue variants, flat decor with road clearance, section gate, LRU picture cache; palette and contrast tests; 13 theme goldens viewed.
- 141. **Node states and walking avatar (done)** — pure node state rules (locked/current/completed, stars, chest, section start, all-done), shared idle pulse controller, avatar walk of at most 6 hops (320 ms per hop, 14 dp arc, landing squash), camera follow 100 ms behind, saved `mapSeenLevel`, section unlock gate slide, banner and confetti with reward jingle and success haptic, reduce-motion direct placement. Unit, controller and widget walk tests pass (58 map tests).
- 142. **Level start sheet and play flow (done)** — shared `startLevelWithHeartGate` used by Home PLAY and map Play (same-level save resumes free, levels 1-10 always, 11+ heart or NoHeartsDialog); flat `LevelStartSheet` with level title, best stars, chest reward note and one Play; locked node shakes and toasts; different-level saved game asks with the existing ConfirmDialog before starting. Widget tests cover sheet, chest note, replay, locked toast, 0 hearts at level 11, level 10 start and leave-progress confirm.
- 143. **Lucky spots and profile schema v4 (done)** — 3 deterministic lucky spots per section inside one chunk and clear of the ends, 30 coins (60 every 10th section), shown only when both neighbour levels are unlocked; flat golden spot widget with 48 dp target, collect bounce and sparkle burst, dim empty marker, sparkle counter in the header pill and one-time all-found toast; idempotent grant `lucky-<section>-<index>` with coinsEarned and light haptic. Profile schema bumped to 4 with `luckySpots` compact string and `mapSeenLevel` (v3 -> v4 migration clamps to highestCompleted+1 <= currentLevel), fixture `profile_v3.json`, docs and tests updated.
- 144. **Home map button and routes (done)** — code-drawn flag glyph `PaintedIconType.mapFlag` / `AppIconType.map`, round Map action first in the Home action row opening `/levels`; Home tests and navigation tests updated (map route opens, old no-map assertions replaced), music test covers `/levels`.
- 145. **Map lab (done)** — debug `/dev/map-lab` with level jump, section step, complete level, walk simulation, section unlock moment, reset lucky spots, reduce motion and geometry debug toggles, live frame timings and a 100-theme thumbnail grid. `test/map/map_lab_test.dart` (2 tests) and music route test pass; analyze clean.
- 146. **Tests (done)** — 129 new tests: 118 in `test/map` (geometry, themes, contrast, node state, controller/walk, lucky spots, start sheet/gate, page scroll/go-to-current/levels/text scale/chunks, chunk widget, reduce motion, lab, 18 goldens), 2 profile v4 tests, 3 Home/navigation map tests, 1 music route test and 5 integration flows on `emulator-5554` (`integration_test/map_flow_test.dart`: fresh 1 -> 2, section 99 -> 101 unlock once, lucky spot persistence, locked toast, no hearts at 11). Full `flutter analyze` clean; full `flutter test` run after map additions; `map_page_test`, `map_chunk_test`, `map_reduce_motion_test`, `map_lab_toggles_test`, `map_start_gate_test` pass; 5 new page goldens and updated Home/daily reward goldens were viewed.
- 147. **Performance and device check (done)** — Profile-mode frame windows on `emulator-5554` (idle 29.9 fps, slow scroll 30.7, fast fling 1->5000 31.0 with avg build 4.67 ms and p90 9.56 ms, 3-hop walk 30.4, section unlock 29.9, lucky collect 30.0; all other build averages <=1.49 ms and p90 <=4.70 ms). Release APK 69,784,024 bytes (+622,592 bytes / +0.59 MiB over the purchases release). Ten device screenshots in `docs/reference/map_*.png`, all viewed; the dark section header contrast bug found in the first capture was fixed (optional `PageHeader.titleColor`, theme contrast title and pill fill) and retested. Details in `docs/map_performance.md`. `flutter analyze` clean; full `flutter test` 1297 pass.
