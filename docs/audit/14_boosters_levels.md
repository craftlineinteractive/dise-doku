# 14 — Boosters and level data

## 1. What I reported (shortened)

My rules: hint, undo, clear decoys and reveal start with **3 hints, 5 undo, 3 clear decoys, 3 reveal** in starting inventory. Levels 1–10: ONLY hint available. Clear Decoys unlocks at **11**. Reveal unlocks at **16**. Hint = places the correct die in the correct empty cell and that die becomes **FIXED** (cannot be moved). Reveal = reveals a hidden clue target; from level 16 some levels (1 or 2 per level) have hidden "?" clues (grey tile with "?"), they reveal themselves when correct dice are placed or when it is the last remaining one (check what that means in code; propose precise rule and mark as question), and Reveal reveals instantly. Clear Decoys removes all decoy dice (tray dice no solution uses). I want ALL 10000 levels regenerated for these rules. Audit: current starting inventory; current unlock levels; how hint works today (free first hint, ad for more, hint die fixed with bulb badge: does fixed hint count as correct?); Reveal today (one hidden clue per use? revealed clues stay hidden for matching?); hidden clue rules in generator and where hidden clues first appear in data (count levels below 16); decoys (first decoy level, does level 11 have decoy?); undo availability in levels 1–10. Query committed JSON with small script and report counts per range: hidden, decoys, locked dice. Describe generator/tier mix (45/40/15) and tests assumptions and which tests break; estimate regeneration effort and APK/data impact. Flag conflicts with earlier decisions (free first hint per level, hint inventory retired in profile, undo unlocked at level 1).

## 2. Current behavior

### Inventory and unlock config

- `GameEconomyConfig` (`lib/core/config/game_economy_config.dart:4-12`): schemaVersion 4, starterCoins 100, **starterUndo 3, starterClearDecoys 1, starterReveal 1**, **no starterHint field**. Prices undo 50, clear 80, reveal 80.
- `PlayerProfile.fromJson` (`player_profile.dart:370-381`): boosters only undo (default 3), clearDecoys (default 1), reveal (default 1); hint not stored/parsed. `boosters` doc comment line 64–65: "Only undo, clearDecoys and reveal are stored. Hint inventory is retired." JSON serializer writes only those three (lines 236–240).
- `BoosterKind` (`booster_kind.dart:3-5`): hint is presentation-only. `EconomyService.addBooster` returns `LimitReached` for hint (line 98); `consumeBooster` returns Success no-op for hint (line 113); `buyBooster` LimitReached for hint (line 122); `applyGrant` skips hint (line 184).
- `BoosterUnlockConfig` (`lib/features/game/application/booster_unlock_config.dart:9-14`): hint **1**, undo **1**, clearDecoys **12**, reveal **16**. `isLocked`, `badgeLabel` lines 17–24.
- `SectionFeatureConfig.section1` (`section_features.dart:27-47`): limitedMoves 11, decoys 11, chest 11, clearDecoys **12**, reveal **16**; `newChipLevels = 3` (lines 57–68) gives NEW chip on unlock level + 2.
- Starter inventory vs request: hint 0 (retired), undo 3 vs 5, clear 1 vs 3, reveal 1 vs 3.

### Hint today

- UI (`game_page.dart:364-392`): `_useBooster(hint)`: if `controller.canUseFreeHint` → `controller.useHint()` free; otherwise `showHintAdDialog` (watch ad + Not now) → rewarded ad `RewardPlacement.hint` → `controller.useHintAfterReward()`. No inventory count is consumed.
- `GameSessionState`/`GameState`: `hintsUsed`/`freeHintUsed` persisted in in-progress save (`game_controller.dart:248`); `canUseFreeHint` true once per level attempt. `useHint` only when `canUseFreeHint` (line 458–461); `_applyHint` uses `HintProvider.plan(game)` (lines 466–493).
- `HintProvider.plan` (`lib/features/levels/domain/solver/hint_provider.dart`): solves from live board with fixed dice fixed and player dice movable; picks solution disturbing fewest player dice; prefers empty cell where tray can supply die, else a wrong player die returned; fallback stored solution. Returns `HintPlan(position, value, returned?)`.
- `GameEngine.placeHint` (`game_engine.dart:216-267`): places `PlacedDie(value: value, isHint: true)`; spends **no move** (`_commit` no cost), clears undo history, takes die from tray stack or from a player die of same value back to tray as needed. `isHint` dice are fixed: `removeFromBoard`/`moveOnBoard`/`replace`/`placeAt` reject with `RejectReason.hintDie` (lines 75, 105, 143, 188, 194, 352 etc.). Engine `hint(state)` method (lines 322–338) is a separate simple suggestion (not used by controller? controller uses HintProvider+placeHint).
- So the hint die **does count as correct** in win check `_allMatched` (evaluates line sums including hint die values; hint die is fixed and cannot move). Display uses `DieKind.hint` with bulb badge (die painter colors, `game_page`/`BoardCell`), UI ring `hintCell`/`hintValue` stays until next player action.
- Free hint: first per level attempt is free; later ones require a rewarded ad; no ad fallback if no fill (toast `toastAdNotAvailable`).

### Reveal today

- `GameEngine.reveal` (`game_engine.dart:368-401`): rejects if over or no hidden unrevealed clues (`nothingHidden` / `unknownClue`); if `clueId` given, reveals only that clue; else if `rules.revealAllHidden` then all hidden; else **only `hidden.first`** (one clue per use). `RuleSet.revealAllHidden = false` default (`rule_set.dart:15, 46`).
- Revealed clue id added to `state.revealedClueIds`; `ClueStatus.isHidden => clue.isHidden && !isRevealed` (`clue_status.dart:42`); `GameState.hasHiddenClues` checks hidden not in revealed ids (`game_state.dart:140-142`).
- **Winning still evaluates all hidden clues' constraints** in `_allMatched` (`game_engine.dart:532-541`) because hidden != skipped; a hidden clue's target is still enforced for win even before reveal. Revealed clues persist in save (`revealedClueIds` in `GameState` JSON lines 170, 205–207) and undo snapshot preserves them (engine undo line 291).
- Reveal spends no move (`_commit` with dice/tray unchanged), clears undo history? `_commit` default `clearHistory: true` (lines 487–516).
- `GameController.useReveal` (`game_controller.dart:549-561`) calls engine.reveal and applies; UI `_useBooster(reveal)` decrements inventory; if no inventory opens `BoosterEmptyDialog` (see #15). No revealed-clue auto-reveal in engine.
- `GameEngine.evaluate` marks `isRevealed` per clue; board cell displays "?" when hidden.

### Clear Decoys today

- `GameEngine.clearDecoys` (`game_engine.dart:340-365`): removes every `isDecoy` die from board and sets decoy tray stacks to count 0; rejects `noDecoys` when none; no move cost; clears history; reports whether free allowance used.
- `GameController.useClearDecoys` (`game_controller.dart:528-547`): first use **ever** is free (`profile.clearDecoysFreeUsed`), later uses consume inventory; `SectionFeatureConfig` unlock 12. Hint first free is per attempt, Clear free is once per profile — two different free-use concepts.

### Generator and data

- `LevelGenerator` (`lib/features/levels/domain/generator/level_generator.dart`):
  - Deterministic seed `seedFor(number, attempt)` with salt; generates tier from `SectionDifficultyMix.standard`, validates, solves, caps solutions, requires obvious step, max 60% filled, validates decoy unusable (`_decoyIsUnusable`).
  - **Decoys** (`lines ~284-308`): `decoyWanted = !relaxed && levelNumber >= 11 && (levelNumber <= 12 || rng.nextDouble() < spec.decoyChance)`; one stack of face ≤6 not used by tray, count 1 (or 2 if `spec.maxDecoyStacks>1`; all tier specs maxDecoyStacks 1). Level 11 and 12 always carry one decoy; later levels random by tier (easy 0.15, medium 0.35, hard 0.55; `tier_spec.dart:98,113,128`), only if tray palette < max 5.
  - **Hidden** (`lines ~312-326`): `!relaxed && levelNumber >= 16 && clues.length >= 3 && rng.nextDouble() < spec.hiddenChance`; at most **one** hidden clue per level (single chosen clue marked `isHidden`). Rates: easy 0.10, medium 0.20, hard 0.30 for levels ≥16 (`tier_spec.dart:99,114,129`).
  - Locked dice: `lockedChance` (easy 0.3, medium/hard 0), `maxLocked` 3 (easy), only easy tier; generated only when `!relaxed`.
  - Move limit: `TierSpec.moveLimitFor` (`tier_spec.dart:141-150`): `levelNumber <= 10 → null` (unlimited); easy `ceil(par*2.2)+4`, medium `ceil(par*2)+3`, hard `ceil(par*1.7)+3`.
  - Tier mix (`section_mix.dart:14-187`): every section 100 levels = **45 easy, 40 medium, 15 hard**; section 1 prefix 10 easy (levels 1–10 easy, 11–30 never hard), no adjacent hard, max non-easy run 3; fallback order if seeded construction fails.
  - Hint/undo are not generator features; they exist on every level (undo unlocked at 1 in `BoosterUnlockConfig`, hint first free).
  - `docs/game_rules.md:52-53` says "R4 decoys are retired. New levels have no decoy stacks" — this **conflicts** with the committed generator/data (decoys appear from 11). Docs are stale.
- **Committed data probe** (`tool/audit_levels_probe.dart`, deleted; log `screens/audit_levels.log`): `assets/levels/section_*.json` 100 files, `total=10000`:
  - `hiddenLevels=1692 hiddenClues=1692 maxHidden=1 twoHidden=0 hiddenUnder16=0 firstHidden=29`
  - `decoyLevels=2267 firstDecoy=11 decoy11to15=2 maxDecoyStacks=1`; locked levels 1538, max locked 3, first hard 31, first move-limit level 11.
  - `sections_not_45_40_15=0` (every section exactly 45/40/15).
  - Per range: 1–10 hidden 0, decoy 0, locked 5 levels/8 dice, hard 0, unlimitedMoves 10; 11–15 hidden 0, decoy 2, locked 1 level/1 die, hard 0; 16–19 hidden 0, decoy 0, locked 0; 20–100 hidden 9, decoy 23, locked 12 levels/27 dice, hard 15; 1–100 hidden 9, decoy 25, locked 18 levels/36 dice, hard 15, unlimitedMoves 10; 101–200 hidden 24, decoy 21, locked 20 levels/34 dice, hard 15; 1–10000 hidden 1692, decoy 2267, locked 1538 levels/3019 dice, hard 1500, unlimitedMoves 10. First hidden levels `[29,37,44,69,71,78,85,88,100,...]`.
  - Note level 11 has a decoy (yes: levels 11 and 12 always), hidden first at 29 (not 16), max one hidden clue per level.

### Regeneration effort / APK

- `tool/generate_levels.dart` regenerates `assets/levels/section_*.json` from generator; earlier measurement ~50 µs/level, all 100 sections ~2.8 s (per progress notes). 100 JSON files, ~58–59 KB each, ~5.9 MB total.
- Changing generator rules (unlocks/decoys/hidden/inventory only affects metadata? hidden 1–2 and hint inventory affect data and profile) regenerates every level's JSON because salt/seeds/rule branches change some levels; deterministic output means stable checksums once generated.
- APK/data impact: asset size roughly same (5.9 MB); hidden 2 per level and new decoy rules may increase JSON slightly; tests that compare level hashes/goldens/level counts will change. Level Lab/all-level tests may take longer but still fast.
- Existing saves: `bestStars`, `highestCompleted`, `currentLevel` stay compatible if level numbers remain 1..10000; in-progress saved game stores full `LevelDefinition` JSON (`game_in_progress` schemaVersion 3, `level` field) so an old saved level can resume with old rules until finished; save validation checks level ID? Need ensure repository accepts saved level. Regenerating while a player has a saved game can show an old-rule level for that one attempt; no crash expected if schema unchanged. If level IDs change (`generated_N` stays), best stars remain meaningful only if level number difficulty/contents may change under a player's feet (stars for replay may differ).

## 3. Root cause

- Inventory: `GameEconomyConfig` lacks starter hints and uses 1 clear/1 reveal (`game_economy_config.dart:8-11`); profile retired hint inventory (`player_profile.dart:64-65, 370-381`, `economy_service.dart:98,113`); `BoosterUnlockConfig` uses undo 1 and clear 12 (`booster_unlock_config.dart:9-14`) and `SectionFeatureConfig` mirrors 12 (`section_features.dart:42-45`); generator hard-codes decoys from 11 and hidden only from 16 max 1 (`level_generator.dart:284-326`); `TierSpec` hidden chance <16 = 0 and max one hidden.
- Hint: current design is free-first-per-attempt + rewarded ad (no stored inventory), not 3 stored hints. `placeHint` makes hint die fixed, so "fixed and counts as correct" is **already true**.
- Reveal: engine reveals one clue per use by default (`revealAllHidden=false`); revealed clues stay revealed; win still checks hidden clue constraints. No auto-reveal-on-correct-dice or last-remaining rule exists in code; "?" clues are purely hidden display until Reveal or win.
- Decoys: generator creates decoys from level 11 and guarantees them on 11–12; docs saying retired are stale.
- Undo: `BoosterUnlockConfig.undo=1` and no generator restriction, so undo is available in levels 1–10 today; request says only hint in 1–10.

## 4. Evidence

- Level: **MEASURED** (JSON counts, file sizes) and **CODE-ONLY** (behavior). Logs `screens/audit_levels.log`; probe source deleted. No runtime test for hint/reveal/decoys was added in this audit; engine/unit tests exist in baseline.
- Counts above. Raw JSON probe output is in the log.
- Screenshots: `screens/game_11_chips_reference.png` (level 11 feature chips), `screens/game_16_chip_reference.png` (level 16 Reveal chip).

### Tests/assumptions likely to break when rules change

- Generator/level tests asserting first decoy at 11, level 11/12 decoy, hidden only from 16 with max 1 (`test/levels/*`, `test/game/level_data*`).
- Tests asserting `BoosterUnlockConfig` values (clear 12 / undo 1), `SectionFeatureConfig` section1 unlocks, booster lock badges, NewFeatureChip levels 12–14 and 16–18.
- Tests asserting starter boosters (undo 3, clear 1, reveal 1) and `GameEconomyConfig` values; profile parse/migration tests.
- Hint tests expecting free first hint / ad flow and `HintProvider`/`placeHint` fixed behavior (partly retained if design changes).
- Clear Decoys free-once-ever + `clearDecoysFreeUsed`, tutorial at level 12, `test/game/clear_decoys_tutorial_test`.
- Any golden/level JSON hash tests, `test/pages/persistence_test`, `integration_test/persistence_flow_test` (saved games/stars).
- Docs `game_rules.md` "decoys retired" and `hearts_and_economy_rules.md` starter table.

## 5. What the fix would need

- Decide and apply unlock matrix: 1–10 only hint; Clear Decoys first at 11 (or keep 12 if chosen; request says 11); Reveal first at 16; Undo from 1 or only hint 1–10? Request says "ONLY hint booster available" in 1–10 → hide/lock Undo, Clear, Reveal there (question: undo from 1 conflicts).
- Starting inventory: add starter hint 3 (re-enable hint storage/inventory in profile + EconomyService add/consume/buy/applyGrant), undo 5, clear 3, reveal 3; update schema/migration (old saves missing hint default 3; existing explicit values preserved or upgraded?). Decide whether hint is inventory or free-first-per-attempt (conflict).
- Update `BoosterUnlockConfig`, `SectionFeatureConfig.featureLevel`/unlock levels, NEW chip windows, booster bar lock badges and tutorial triggers (level 11 clear tutorial; level 16 Reveal tutorial; see #7).
- Hint: keep `placeHint` fixed hint die + bulb (already satisfies fixed/correct); change cost from free+ad to 3 inventory (or decide hybrid); remove/replace `HintAdDialog` and `freeHintUsed` save field if inventory replaces it; update `hint_ad_dialog` / `BoosterEmptyDialog`.
- Reveal: define auto-reveal rule (hidden clues reveal when correct dice placed on their line / when last remaining hidden clue) and whether win requires reveal; current engine enforces hidden target in win and does not auto-reveal. Add 1–2 hidden clues per level from 16 in generator; decide Reveal all or one per use; update `GameState`/engine/tests/save.
- Decoys: decide whether decoys remain a feature (request says Clear Decoys and decoy rules, so keep generator decoys from 11 and fix stale docs); set decoy counts/first level per rules; ensure level 11 has decoy for tutorial.
- Regenerate all 10,000 levels (own prompt) after generator/config changes; update hashes/tests/docs; validate solver, tier mix 45/40/15, hard 15/section, no hidden <16, first decoy 11, hidden count 1–2/level from 16.
- Handle saved games: tolerant load of old `game_in_progress` (old level definition still valid), bestStars preservation, no crash if saved `freeHintUsed` or old boosters keys exist; optional one-time reset of in-progress.

## 6. Rules and validations

- Starting profile (new player): hints 3, undo 5, clear 3, reveal 3 (or approved alternative); existing saves migrate without losing owned boosters.
- Booster availability: levels 1–10 show only Hint (or approved Undo decision); Clear Decoys unavailable before 11; Reveal unavailable before 16; lock badges/toasts match config; NEW chips on unlock level + next two.
- Hint places a correct die in a correct empty cell, fixed (cannot move/remove/replace, rejected with `hintDie`), counts toward win; consumes one hint (or approved free/ad rule), never a move, no negative stock.
- Reveal reveals a hidden clue target; no hidden clue below 16; 1–2 hidden per level from 16 per approved distribution; auto-reveal rules deterministic; revealed ids persist and undo restores; win behavior documented/tested.
- Clear Decoys removes all board+tray decoys, no move cost, rejects when no decoys, consumes one stock only on success.
- Data: 10000 levels valid; each section 45 easy/40 medium/15 hard; constraints (solver count, obvious step, max filled, move limits); deterministic regeneration reproduces byte-identical JSON.
- Regeneration does not crash and level numbers/stars remain usable; tests updated.

## 7. Tests to add

- Config/profile tests: new-player starter inventory; old-save migration adds defaults; hint inventory add/consume/buy/grant.
- Unlock tests: for levels 1,10,11,12,15,16 booster lock states, NEW chips, tutorial triggers.
- Hint tests: fixed die rejected on move/remove/replace; hint die value correct and win completes with hint; stock decremented once; no move cost; no stock → dialog/flow per new design.
- Reveal tests: one or all hidden per rule; auto-reveal-on-correct-dice/last-remaining cases; no hidden below 16; 1–2 hidden per level from 16; win/unrevealed behavior; undo after reveal.
- Generator/probe tests: full 10000-level validation of new rules (hidden counts, decoy first level, unlock-independent data), plus regeneration determinism hash.
- Update existing booster/hint/reveal/clear tests/goldens and persistence saved-game compatibility.

## 8. Risks and side effects

- Regenerating all levels changes every level layout/clues, invalidating saved games and bestStars semantics for players mid-run; fixed-star levels no longer same difficulty.
- Changing unlock values affects tutorial triggers, feature chips, boosters tests and UI goldens extensively.
- Re-enabling hint inventory reverses an earlier decision ("hint inventory retired") and touches schema/profile; without schema bump, old saves need tolerant defaults.
- Making hint fixed is already true; switching hint to inventory may remove the free first hint users know.
- 2 hidden clues per level from 16 raises difficulty and solver time/JSON size; tests with node caps may fail.
- Decoy docs conflict: need decide doc vs data; keeping decoys contradicts `game_rules.md` "retired" text.
- Undo locked in 1–10 may make early levels stricter than earlier test expectations; undo is a core recovery tool, decide.

## 9. Open questions

- Confirm unlock levels: Clear Decoys **11** (code has 12), Reveal 16, and are Undo/Clear/Reveal all hidden on 1–10 (only Hint) or does Undo stay from 1? Request says only Hint; recommendation: lock Undo too, but keep starter undo 5 for level 11+. Decision needed.
- Hint model: 3 stored hints consumed per use, or keep free-first-per-attempt + ad? Request says start with 3 hints; recommendation: stored hint inventory 3, with ad refill at 0 (reconcile with #15). Remove `freeHintUsed` save field if inventory.
- Auto-reveal rule: exact condition for hidden clues to reveal themselves? Proposal: reveal when every clue on that line/board matches except this hidden clue can be inferred, OR this is the last unrevealed hidden clue and all placed dice match the solution; owner must confirm. Simpler alternative: hidden clues reveal automatically when the player places a correct die in that clue's line (or when last remaining hidden clue). Mark decision needed.
- Hidden clue count: 1 or 2 per level from 16 — exact distribution (e.g. random 1–2, guaranteed 2 on some levels)? Proposal: 1 for levels 16–20, random 1–2 from 21, hard tiers more likely 2.
- Decoys: keep them as an active mechanic (and fix docs) or actually retire them? Request describes Clear Decoys and decoy definition, so recommendation: keep decoys from 11.
- Regenerated levels vs saved games/bestStars: reset in-progress games and bestStars for launch, or keep stars by level number? Recommendation: launch reset of progress/bestStars for testers (pre-launch), document for production migration later.
