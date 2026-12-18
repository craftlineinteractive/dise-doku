# DiceDoku — task plan (UI design system + shared kit)

Scope: design system and shared UI kit only. No game logic, no real screens; the
debug-only `/dev/ui-gallery` is the only screen.

## Steps
1. **Onboard** — reuse `AppAssets` and the bundled Fredoka/Lilita One fonts; add `flutter_riverpod`, `go_router`, `flutter_animate`, `lottie`, `flutter_svg`, `equatable`.
2. **Tokens** — colours, gradients, radii, spacing, shadows, durations, curves, text styles, theme (NoSplash, no Material page transitions).
3. **Feedback hooks** — `UiFeedback` interface + `NoopUiFeedback` behind `uiFeedbackProvider`.
4. **Background & layout** — animated sky with bokeh/dice silhouettes (lifecycle-paused), `GameScaffold`, `GameTopBar`.
5. **Icons** — `AppIcon` over existing assets (SVG/PNG, tinted, 48 px PNG cap) + 6 code-drawn glyphs + fallback.
6. **Buttons** — `PressableScale`/`PressableSink` mixins, `GameButton` (5 variants × 3 sizes + states + watch-ad), `IconGameButton`, `BoosterButton`.
7. **Panels & popups** — `GamePanel` (light/dark/inset), painted `RibbonHeader`, `GameDialog`/`showGameDialog`, Confirm/Info/Reward/NoHearts dialogs, `GameBottomSheet`, queued `GameToast`.
8. **Indicators/controls** — hearts (pulse/break), coins, stars, progress, badge, loader, switch, slider.
9. **Routing** — `gamePage`/`gamePopPage`/`gameRoute`, placeholder router with `/` → `/dev/ui-gallery`.
10. **Dev gallery** — every widget, variant, state, dialog/sheet/toast, text-scale slider 1.0–1.5.
11. **Tests** — widget tests + goldens + feedback provider tests.
12. **Verify** — `flutter pub get`, `flutter analyze`, `flutter test`, profile run.

## Phase 2 — game visuals (done)
13. **View models** — `DieVisual`, `ClueVisual`, `BoardCellVisual`, `BoardVisual`, `TrayVisual` in `lib/features/game/presentation/models`, plus `MockBoards` (4 boards) for the gallery and tests.
14. **Dice** — `DiePainter` (cream face, lip, gloss, pip shading, 1 is red), `DiceWidget` with locked/decoy/ghost/dragging states, and the land/shake/poof/wiggle animations.
15. **Cells and clues** — inset `BoardCell` with hover/invalid/hint glows; `ClueTile` + `AnimatedClueTile` (cross-fade, number tween, check pop, sparkle ring, hidden flip).
16. **Board layout** — `BoardView` solves the cell size from the box, places cells and clue gutters, wraps the board in the inset `GamePanel`.
17. **Tray, boosters, HUD** — `DiceTray`/`TraySlot` with ghost slots, `DiceFloatingGhost`, `BoosterBar`, `GameHud`.
18. **Preview** — `/dev/game-preview`: board picker, 3 device sizes, text scale, throwaway `DemoBoardController` for tap-to-place.
19. **Tests and verify** — pip unit test, layout, semantics, tray and 11 goldens; profile run.

## Phase 3 — all pages (done)
20. **Plan** — `docs/pages_plan.md`: routes, per-page sketches, providers, tests.
21. **Routing** — `AppRoutes`, `AppNavigation`, `gameRoute(stateBuilder:)`, game-style `NotFoundPage`, all nine routes, splash as the initial route, dev routes behind `kDebugMode`.
22. **Mock state** — `playerMock`, `settingsMock`, `shopCatalogMock`, `dailyRewardMock`, `levelsMock`, `gameScreenMock`, all in `features/<feature>/data/mock/`.
23. **Pages** — splash (1.6 s + preload hook), home (PLAY pulse, floating dice, double-back exit), levels (chunked winding map, world gradients, node states), game shell (HUD, board demo, tray, boosters, tutorial, leave/restart confirm), settings, credits (tiny Markdown parser), shop (tabs + cards), daily reward calendar.
24. **Flows** — win dialog (stars, moves vs par, coin count-up, confetti fallback), lose dialog (sad die, heart break, retry cost), booster-empty dialog, no-hearts dialog, reward dialog.
25. **Polish** — shared `PageHeader`, `GameTabBar`, `StaggeredEntrance` (reduce motion honoured), `TutorialOverlay`, semantic labels and 48 px targets everywhere, tokens only.
26. **Tests** — 9 page test files: navigation, home, levels, settings/credits, shop, game flows, 7 goldens, layout at 360x640 (±1.3x), 390x844, 430x932.
27. **Verify** — `flutter pub get`, `flutter analyze`, `flutter test` (105/105), profile run on the emulator.

## Constraints
- Tokens only: no hard-coded colours, radii, sizes or durations in widgets.
- One press animation, one panel look, one dialog shell (DRY).
- Files stay around/under 300 lines; private parts split into `_parts` files.
- Semantics + 48×48 touch targets on every interactive widget.

## Phase 4 — flat redesign (done)
28. **Plan** — `docs/flat_redesign_plan.md`: every file changed, deleted or added, and the tests/goldens affected.
29. **Remove the level map** — `/levels` route, the `levels` feature (page, map view, node button, path painter, 120-level mock), its tests and golden, the Home "Levels" button and `goLevels()` are gone. `currentLevelProvider` in the player mock owns linear progression.
30. **Flat tokens and kit** — no lip colours, no component gradients, one soft shadow token. `GameButton`/`IconGameButton`/`BoosterButton`/`GamePanel`/`GameDialog`/`PageHeader`/indicators/controls/toast/sheet are flat. `ChunkyFace`, `RibbonHeader`, `OutlinedText` strokes and the blur barriers are deleted. `OutlinedText` now draws plain text.
31. **Flat game art** — `DiePainter` (flat face, flat pips), flat cells with fill-tint states, flat clue tiles with flat badges, flat board panel and tray, flat moves pill. Dice animations kept; the dragged die is the only shadowed component.
32. **Pages** — home (no version text, three actions), settings (flat rows, version above the banner), shop, daily reward, splash, background (static sky, no animation), win/lose dialogs reduced to fit 360x640.
33. **Banner slot** — `shared_widgets/ads/banner_slot.dart`: reserved 60 px on every screen except splash, collapses to 0 when ads are off, debug placeholder, AdMob hook.
34. **Performance** — blur, one shadow token, no animated background, no home idle pulse; see `docs/perf.md`.
35. **Tests and verify** — goldens regenerated and reviewed, banner-slot tests, layout matrix at 360x640 / 390x844 / 430x932 with 1.0x and 1.3x text, analyze clean, full suite green.

## Constraints (flat redesign)
- Solid fills only. The sky keeps one soft gradient.
- No border, no outline, no thick text stroke. State = fill, opacity, scale or badge.
- One shadow: `AppShadows.overlay` for dialogs, sheets and the dragged die.
- Titles are plain bold text; no ribbon, no diamond.

## Phase 5 — real game rules engine (done)
36. **Plan and cleanup** — `docs/rules_engine_plan.md` (layers, class list, test list) and `docs/game_rules.md` (every rule and flag). Icons already carried a `viewBox` fix; the credits parser now drops rules, flattens table rows and strips inline markers.
37. **Domain model** — `lib/features/game/domain/models`: `Position`, `DieValue`, `Cell`, `PlacedDie`, `ClueSide`/`LineConstraint`/`SumConstraint`/`Clue`, `TrayStack`, `RuleSet`, `LevelDefinition` (+`validate()`), `GameState`/`GameSnapshot`/`GameStatus`, `ClueStatus`, sealed `ActionResult`. Immutable, Equatable, JSON round trip.
38. **Engine** — `GameEngine` (pure, returns `(GameState, ActionResult)`), `LineSums`, `LevelScore`. Never mutates, refuses actions after a win or a loss, win beats lose on the last move.
39. **Sample levels** — `SampleLevels` (4x4, staggered 5x5, locked, hidden, decoys) with derivable targets and a `SampleLevelRepository` that cycles them.
40. **Unit tests** — 136 pure-Dart tests, 90.6% line coverage of the domain folder (93.9% with the mapper and controller tests).
41. **Connect the screen** — `GameStateMapper` and `GameController`; tap-only play, shake plus toast on a refusal, real win/lose dialogs and stars. `DemoBoardController` and `gameScreenMockProvider` deleted.
42. **Verify** — analyze clean, 303 tests pass, device pass on `emulator-5554`: all five sample levels won by tapping, a real loss, hint, undo, reveal and clear decoys, both result dialogs, and the game screen at 360x640 (the debug buttons were removed because they covered the board there).

## Phase 6 — level generator (done)
43. **Plan** — `docs/level_generator_plan.md`: files, algorithm, difficulty table, solver, score and tests. `RuleSet.underTargetShowsMismatch` added (default on).
44. **Difficulty curve** — `lib/features/levels/domain/difficulty_curve.dart`: `DifficultyCurve.paramsFor(n)` gives the box, dice, givens, hidden clues, decoys, weights, par and move limit. Four tiers, plateau after 21, a four level wave, no boss levels.
45. **Generator** — deterministic xorshift32 seeded by level number, compact shape, derived clue sums, greedy givens, tray and decoys, star and move budget, validated and solver-checked, relaxed retries.
46. **Solver** — backtracking with line-sum pruning, `countSolutions`, and difficulty scoring with an easy ceiling of 45.
47. **Solver hints** — `HintProvider` solves from the live board and never points at an occupied or locked cell.
48. **Repository** — `GeneratedLevelRepository` with a 50 level LRU cache, background prewarm of the next three levels, samples kept as the fallback.
49. **Tests** — determinism, sweep of 1 to 2000, timing, hints, stars, move limits, and a `docs/level_table.md` report.
50. **Level lab** — debug-only `/dev/level-lab`, with a number field, the stats for the level, the board, solve and reset, and a button that opens the level in the game. `--dart-define=INITIAL_ROUTE=/dev/level-lab` starts the app there.
51. **Calm clues** — the game screen and the lab run the engine with `underTargetShowsMismatch = false`, so a half-built line stays neutral and only a line past its target turns red. The engine default is still strict.
52. **Verify** — analyze clean, 415 tests pass, sweep of 1 to 2000 stays far under the easy ceiling, and a device pass on `emulator-5554` (debug): levels 1 to 12, 40, 100, 500 and 1000 all won by tapping alone with no hints, the next level came up with no wait, the 3x3 board fits 360x640 with the banner slot, and the 3x4 board passes the layout test at 360x640, 390x844 and 430x932 at normal and 1.3x text.

## Phase 7 — level rules v2 (done)
53. **Plan** — `docs/level_rules_v2_plan.md`: the six rules, the model changes, the wave, the JSON shape and the test list. `progress.md` and `docs/game_rules.md` follow.
54. **Rules in the model** — empty boxes, a reusable palette (`count == null`), nullable `moveLimit`/`movesLeft`, the `∞` pill, palette-only tray, new star thresholds, R2/R5/R6 in `validate()`, `schemaVersion: 2`.
55. **Solver** — the palette solver: a cell takes a face or stays empty, empty branches are free, `maxPlacements` caps a search at par, `smallest` returns the fewest dice.
56. **Wave** — five level sawtooth, peaks above the four before them, 1x3 first level, unlimited moves 1 to 12, `par*2+5` then `par*1.8+3`, empty boxes, capped big faces, no decoys, hidden clues only from level 31.
57. **Score** — 0 to 35, a peak above the four levels before it, checked over levels 1 to 2000.
58. **Generator** — R5 coverage, palette values, palette tray, obvious first step, par-sized solution, node limits.
59. **Sections and repository** — `tool/generate_levels.dart`, ten section files, `AssetLevelRepository` (isolate parse, cache of three, preload, fallback), the Riverpod wiring, `main` preload, lab section/tags/peak.
60. **Tests** — new repository and section tests, curve/generator/solver/sweep/table tests rewritten for v2.
61. **Verify** — analyze clean, full suite green, device pass on `emulator-5554`.

## Phase 8 — game screen UI fix pass (done)
62. **Plan** — `docs/game_ui_fix_plan.md`: 20 things seen on the device and the seven-step fix list.
63. **Only playable cells** — `CellPainter` is one flat rounded fill (no shadow, no rim, no gradient); a cell with no clue on its row or column draws nothing; the shadow tokens are gone.
64. **Per-line colours** — `LineColorPalette` (blue, amber, purple for rows; teal, pink, orange for columns) and `LineColors` pick one hue per line, never shared by a neighbour. A clue wears its line's strong tone, a cell takes its row's soft tint plus a bar of its column colour, and status rides on the badge: check, cross with a shake, and a hidden tile with a colour dot.
65. **Sizing and die fit** — `BoardSizing.cellFor` = `available / max(rows + gutter, cols + gutter)`, clamped to 36..64 and snapped to the device pixel grid. A die is drawn at the cell's exact size, radius and origin (`tight`), so no grey ring is left around it.
66. **Top bar** — home and restart on the left, a screen-centred title, and two fixed chips: heart with count, and the number over MOVES (amber at three, red at none, a code-drawn infinity sign when the level has no limit). The old moves pill is deleted.
67. **Bottom stack** — 16 dp tray to boosters and 12 dp boosters to banner, tray dice at a 48 dp target, a flat accent fill on the selected slot, and no Clear button on a level with no decoys.
68. **Tests** — boards 3x3 to 7x7 at three sizes and two text scales, the cell solver and its snapping, die rect equals cell rect, HUD chip size/colour/label tests, and new goldens for the chip states and levels 2 and 5.
69. **Verify** — analyze clean, 520 tests pass, device checks at 360x640 and 430x932.

## Game screen match (target screenshot)

- A0 plan: `docs/game_screen_match_plan.md` (done)
- A1 flat background + board panel (done)
- A2 dice and clue tiles (done)
- A3 top bar, moves chip, hearts row (done)
- A4 tray, boosters, banner (done)
- A5 tests and device check (done)

## Phase 9 — die lift and recessed wells (done)

70. **Plan** — `docs/die_lift_and_wells_plan.md`: the well and lift tokens, the files, how a drag runs and the test list.
71. **Wells** — `CellWellSprites` records one well picture per cell size and floor colour: a navy-grey top-left inner shadow, a white bottom-right highlight. A die keeps an even rim of floor on all four sides.
72. **Lift** — `DieLift` holds the numbers (scale 1.12, rise 0.22, lip 0.035 to 0.09, shadow 0.55 by 0.10 at 0.20). One `LiftedDie` makes its controller on the first lift only, and paints a cached radial ground shadow. The die side is beige and thickens as it rises.
73. **Tap lift** — a tapped tray die or board die rises with the pop curve and settles with a squash. Undo, restart and `clearLift` put it down; no controller exists while every die rests.
74. **Drag** — `BoardGeometry` reports the real cell rects; a pan on a tray die or a board die carries one floating die, tints the hovered well valid or invalid, and on drop places, moves or returns the die to its tray stack. A pause, restart or drop outside cancels the drag.
75. **Tests** — lift math at 0, 0.5 and 1, the well cache key, the lift and release widget, the tap path next to the pan, drag tray to well, drag back, drop outside, locked die, and a floating die that does not outlive the drag. Well, lift and tray goldens, and the page goldens at the existing sizes.
76. **Check** — analyze clean, full suite green, the comparison images in `docs/reference/compare_wells.png` and `compare_tray_lift.png` read by eye, and the "Die lift lab" in `/dev/ui-gallery`.

## Part A — rules, engine and level data (done)

77. **Plan** — `docs/features_and_generation_plan.md`: every rule as a value table, the file list, the JSON changes and the tests (A0).
78. **Engine** — replace on an occupied normal cell as one atomic undo step, the `hint` die kind that the solver places without a move and without disturbing a player die, the undo barrier after a hint or Clear Decoys, and the free first Clear Decoys allowance (A1, `6400482`).
79. **Schema v3** — `tier`, explicit `moveLimit`, decoy flag per stack, `schemaVersion 3`, 100 sections of 100 levels, `LevelsExhausted` at 10001, `SectionFeatureConfig` for section 1, lab stats (A2, `a5d02e4`).
80. **Generator** — `SectionDifficultyMix` (45/40/15, placement constraints), `TierSpec` (final numbers), decoy proof by the solver, deterministic bytes, `--all` and the level table (A3, `ddbedf4`).
81. **Tests** — 18 tests over all 10000 levels plus 23 focused rule tests (A4, `6a5bcf5`).
82. **Verify** — analyze clean, full suite green, device pass and the report (A5). Part B waits for "continue Part B".

## Phase 10 — Part B: gameplay features, screens and languages (done)

83. **Hint UI** — the hint ring finally shows (`hintCell` is set), a hint die
    stays fixed, and a spent free hint opens the ad dialog that hands one over
    (`hint_ad_dialog.dart`).
84. **Free chips** — the free first hint and the free first Clear Decoys draw a
    green dot and stay tappable at 0, so no empty-booster dialog blocks them.
85. **Finish animation** — `DiceFinishPop` hops every die once on a win before
    the dialog; reduce motion skips it.
86. **Win reward** — coins and the unlock are given on the win, not on "Next
    level"; one win, one dialog.
87. **Tray ghost** — the dragged die leaves an empty tray slot while a finger
    carries it.
88. **Daily reward** — the splash asks home to show the calendar once per
    launch, so the red dot is not the only way in.
89. **Language picker** — a Language row in Settings, a sheet with the native
    name of every shipped language, and a check on the current one.
90. **Translations** — `tool/translate_l10n.dart` writes `app_<locale>.arb`
    from the English template with the placeholders and digits protected;
    24 languages ship now (see progress.md), the rest wait for the endpoint.
91. **Fonts** — `fontFamilyFallback` adds the system families for Cyrillic,
    Arabic, Devanagari, Chinese and Japanese.
92. **Verify** — analyze clean, 523 tests pass, settings and the language sheet
    checked by eye, the app run in Russian on the emulator.

## Phase 11 — Part B audit, gaps and level load fix (done)

93. **Audit** — `docs/part_b_audit.md`: 1 DONE, 4 MISSING, 5 PARTIAL
    (`2075701`).
94. **Level load** — the game page awaits the section through
    `AssetLevelRepository.levelLookup` and shows the loader meanwhile; the
    sample level is used only for a missing or corrupt section, with a logged
    warning. Tests open levels 250, 5000 and 10000 directly (`951b192`).
95. **Banner host** — one `BannerHost` in the `MaterialApp.router` builder,
    below the navigator, hidden only on splash; the per-page `BannerSlot` is
    gone (`5817f7d`).
96. **Tutorial and chips** — level 12 forced Clear Decoys tutorial with a
    spotlight that blocks other input, and `NewFeatureChip` for the unlock
    level plus two, newest first; button NEW capsule on Clear Decoys and
    Reveal (`bfca3e9`).
97. **Completed screen** — `/level-complete/:level` with huge level number,
    bouncing dice, chest card, Continue and Home; `ChestRewards`; level 10000
    shows "All levels completed"; the win dialog is removed (`5061b1e`).
98. **Haptics and daily table** — `HapticUiFeedback` on the existing
    `UiFeedback` seam, finish ticks and success bump, reduce motion handled;
    `DailyRewardTable` with the fixed 7 days (`192ea52`).
99. **Integration test** — `integration_test/app_flow_test.dart` with real
    taps and drags on the emulator: solve, drag out and back, replace, and the
    level 12 tutorial block (`8b247d6`).
100. **Verify** — analyze clean, 567 widget/unit tests pass, 4 integration
     tests pass on `emulator-5554`, changed goldens regenerated and read,
     device screenshots in `docs/reference/part_b_*.png`, translation
     throttle recorded in `docs/translation_status.md`.

## Phase 12 — Persistent data layer (steps 0 to 8)

101. **Plan and docs** — `docs/save_data_plan.md`, `docs/save_schema.md`,
     `docs/hearts_and_economy_rules.md`; packages `path_provider`, `clock`.
102. **Storage and profile** — `JsonStore` (file with atomic write, `.bak`
     recovery, corrupt quarantine, memory with failure switch), `WriteQueue`,
     `PlayerProfile` with stars codec and migration chain, profile repository
     and controller, `bootstrap()` before `runApp`.
103. **Economy** — sealed `EconomyResult`, atomic `EconomyService` with grant
     ids and recent grants, config prices and win reward once per level,
     chest pending/opened, free first Clear Decoys.
104. **Hearts** — pure `HeartRules`, 30 minute refill, clock rollback guard,
     unlimited hearts field, live ticker, NoHeartsDialog ad/coin refill.
105. **Daily reward** — real date claimability and streak rules, idempotent
     grant id, splash auto-open only when claimable.
106. **Game save, settings, language** — in-progress store and resume,
     persistent settings and locale repositories.
107. **Wiring and cleanup** — replaced mocks removed, save lab at
     `/dev/save-lab`.
108. **Tests** — unit, widget, layout and integration tests; goldens updated.

## Phase 13 — sound, music, haptics and Sound lab

109. **Plan and docs** — add `audioplayers` 6.8.1; `docs/audio_plan.md`,
     `docs/audio_events.md`, `docs/sound_choices.md`.
110. **Audio engine** — config, SFX pools, two-player music controller with
     cross-fade/duck, jingles, lifecycle and settings, degraded mode.
111. **Music director** — pure route mapping, router observer, splash preload.
112. **Game events (done)** — `GameEvents` + `AppGameEvents`, `AudioUiFeedback`,
     controller helpers and all wiring.
113. **Credits and assets (done)** — register alternates, credits unit test; release APK +1,066,900 bytes.
114. **Sound lab (done)** — debug route `/dev/sound-lab`, linked from the gallery.
115. **Tests and device check (done)** — unit, widget and integration tests; Sound lab screenshots; loop gap about 86 ms on the emulator.

## Phase 14 — Lottie animation layer

116. **Plan and docs (done)** — `docs/lottie_plan.md`, `docs/lottie_assets.md`; lottie 3.7.0 was already a dependency; no JSON in `row_assets/`, all roles on fallback.
117. **GameLottie widget and cache (done)** — `LottieCache`, `LottiePolicy`, `GameLottie` and their unit/widget tests.
118. **Integration points (done)** — confetti/sparkles, chest, reward coins, heart break/refill, tutorial hand; each keeps its code-drawn fallback.
119. **Lottie lab (done)** — `/dev/lottie-lab` with status, metadata, preview, play/loop/scrub, force fallback, reduce motion, background, live counter.
120. **Tests (done)** — role table test, lab split below 300 lines, full `flutter test` (one golden regenerated and viewed), emulator integration with and without `FORCE_LOTTIE_FALLBACK`.
121. **Performance check (done)** — profile-mode probe, two runs (normal and `FORCE_LOTTIE_FALLBACK=true`); no file ships so the with-file column is not applicable; `docs/lottie_performance.md` records the fallback numbers and states the emulator GPU limit.

## Phase 15 — real ads (AdMob), consent and "+3 moves"

122. **Plan and docs (done)** — `docs/ads_plan.md`, `docs/ads_setup_for_owner.md`; added `google_mobile_ads` 9.3.0 and `app_tracking_transparency` 2.0.7; documented limits and sample IDs from the official docs; commit `docs: ads plan`.
123. **Platform setup, consent and SDK init (done)** — `AdsMode` fake/test/live, sample/test/live IDs, `AdSdk`/`GoogleAdSdk`, UMP consent service, `AdsGate` and runtime, startup after first frame with 2 s step timeouts and one resume retry, ATT after UMP on iOS, Android manifest placeholder from git-ignored `local.properties`, iOS xcconfig/Info.plist with sample defaults and SKAdNetworkItems, Settings "Privacy settings" row only when UMP requires it, three new l10n keys with English fallback in every ARB.
124. **Rewarded ads (done)** — `RewardedAdService`/`RewardPlacement` (`hint`, `boosterRefill`, `heartRefill`, `extraMoves`), `AdmobRewardedAdService` (one preloaded ad, 55 min stale discard, backoff 2..60 s via `AdRetry`, grant only on earned, double-tap block, audio suspend/resume in all paths, 10 s cancellable loading overlay), wired hint, booster and heart placements; removed the old seam.
125. **Banner (done)** — real adaptive anchored banner in `AdaptiveBannerView` inside the persistent `BannerHost`; created once and kept across routes; height from startup adaptive size via `bannerSlotHeightProvider` (60 px fallback until known, 0 when disallowed/removed); retries on load failure with `AdRetry`; fake mode keeps placeholder; collapsed on splash; white reserved box while loading.
126. **Interstitial (done)** — shown only when leaving Level Completed via Continue or Home. Pure `shouldShowInterstitial` checks AdsGate, level >= 5, 3 completed levels since last, 180 s gap since last interstitial or last rewarded end, 5 min install grace, daily cap 8, ad ready. Not ready -> navigate at once and preload. Counters persist in profile (`lastInterstitialUtc`, `completedSinceInterstitial`, `interstitialsToday`, `interstitialsDate`); wins bump the completed counter; one navigation guard; NoHeartsDialog path never shows an ad.
127. **Extra moves after a loss (done)** — pure engine `addMoves(state, n)` with `bonusMoves` (movesLeft = 3, status playing, history cleared), saved in game state; attempt id and `extraMovesUsed` saved in game-in-progress; Lose dialog keeps open on false, closes play on true; controller restores play, saves, refunds the loss heart once via grant id `extra-moves-<level>-<attemptId>` (capped at max); offer hidden on levels 1-10 and after one use per attempt; rules documented.
128. **Profile schema v2 (done)** — schema 2, `adsRemoved` flag, interstitial counters persisted, v1 -> v2 migration with fixture `test/fixtures/profile_v1.json`, unknown newer-version passthrough test now uses v3, `adsRemovedProvider` reads the profile so AdsGate and banner collapse react to it, save schema docs updated.
129. **Ads tests and integration (done)** — 150+ new unit/widget tests (`test/ads/`: modes and IDs, AdsGate truth table, consent states, startup order and timeouts, retry backoff, rewarded behavior, interstitial service, policy boundaries; widget tests for privacy row, banner collapse/retry and route identity, extra moves flow, interstitial navigation). Integration `integration_test/ads_flow_test.dart`: fake-mode +3 moves with kill/restore, and one real-SDK test-mode smoke test (init, sample rewarded + interstitial loaded, one banner view across routes). Test harness defaults to fake ads.
130. **Device check and release (done)** — Emulator integration fake flow and real-SDK smoke passed; test-mode screenshots captured; live release without IDs starts cleanly and logs missing IDs; test-mode release built for phone testing. Fixed R8 keep rule for WorkManager Room database after the first release build crashed at startup.

## Phase 16 — real in-app purchases

131. **Plan and docs (done)** — `docs/purchases_plan.md`, `docs/purchases_setup_for_owner.md`; added `in_app_purchase` 3.3.2 (android 0.5.5, storekit 0.4.17+1); read package docs and source.
132. **Gateway, catalog, fake store (done)** — purchase modes, six-product catalog, models, real and fake gateways, providers.
133. **Profile schema v3 (done)** — purchase history, entitlements, purchase count, v2 -> v3 migration.
134. **Purchase service and grants (done)** — startup listener, verification, atomic grants, flush before complete/consume, pending, restore, unlimited hearts, ads removed.
135. **Shop and entry points (done)** — real store prices, states, restore in Shop and Settings, Home remove-ads deep link, NoHearts unlimited button.
136. **Purchase lab (done)** — debug `/dev/purchase-lab`.
137. **Tests and device check (done)** — 126 new tests (107 in `test/purchases`, 12 in profile/hearts/shop tests, 7 integration); full `flutter test` 1176 pass, `flutter analyze` clean; 6 fake emulator flows pass and one store-mode smoke records the honest unavailable result; release store-mode APK 69,161,432 bytes (+887,019 bytes over the ads baseline), BILLING permission checked, 9 screenshots in `docs/reference/`, details in `docs/purchases_device_check.md`.

## Phase 17 — level map

138. **Plan and docs** — `docs/level_map_plan.md`, `docs/map_themes.md`.
139. **Geometry and chunks** — pure geometry, reverse lazy chunk list, route `/levels`, header and go-to-current button.
140. **100 section themes** — 10 base themes, hue variants, flat decor, gate and picture cache.
141. **Nodes and avatar** — node states, chest badges, semantics, walk animation and section unlock.
142. **Start sheet and play flow** — level start sheet, shared heart start gate, leave-progress confirm.
143. **Lucky spots and profile v4** — 3 deterministic spots per section, idempotent coin grants, schema v4 migration.
144. **Entry points** — Home Map button, router and `goLevels()`.
145. **Map lab (done)** — debug `/dev/map-lab` with level jump, section step, complete level, walk simulation, section unlock moment, reset lucky spots, reduce motion and geometry toggles, live frame timings and 100 theme thumbnails; `test/map/map_lab_test.dart` pass.
146. **Tests (done)** — 129 new tests (118 map unit/widget/golden, 2 profile, 3 Home/navigation, 1 music, 5 emulator integration flows); analyze clean; goldens viewed.
147. **Performance and device check (done)** — profile frame windows on emulator-5554, 10 screenshots in `docs/reference/map_*.png` (all viewed), header contrast fix, release APK +622,592 bytes, details in `docs/map_performance.md`; analyze clean, full `flutter test` 1297 pass.
