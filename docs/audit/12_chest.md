# 12 — Chest: levels 1–10, progress animation, tap to open

## 1. What I reported (shortened)

After level 11 the chest has no animation in progress and in levels 1–10 the chest UI must not be shown at all. Describe what Level Complete shows today for each range (1–10, 11–19, 20, 30...), what the chest bar and animation do, why the bar shows no progress animation (is progress computed from profile? is there a tween?), what "Tap to open" does, how it relates to the NEW chip and `SectionFeatureConfig` (chest unlock level 11), and which Lottie/fallback animation is used. Reproduce screenshots for levels 5, 12, 19, 20, 21 if possible.

## 2. Current behavior

- **Chest rules** (`lib/features/rewards/data/chest_rewards.dart`):
  - `firstChestLevel = 20`, `levelsPerChest = 10`, `featureLevel = 11` (lines 22–30).
  - `isChestLevel(level)` = level ≥ 20 && level % 10 == 0 (lines 33–34); `numberFor(level) = level/10 - 1`.
  - `isLocked(level) = level < 11` (line 50).
  - `fillFor(level, {opened})` (lines 55–60): locked → 0; chest level → opened ? 0 : 1; else `(level % 10) / 10`. So level 11 → 0.1, 12 → 0.2, …, 19 → 0.9, 20 → 1.0 (ready), after open → 0 and levelsToChest = 10; 21 → 0.1.
  - `forChest(number)`: coins 100 + 20 × number, undo 1, clearDecoys from chest 2, reveal from chest 3 (lines 39–45).
- **Level Complete** (`lib/features/game/presentation/pages/level_complete_page.dart`):
  - Always builds `_ChestCard(level, opened, bob, onTap)` in the body (lines 278–288) — no conditional hiding for levels 1–10.
  - `_ChestCard` (lines 452–...): `locked = ChestRewards.isLocked(level)`, `fill = ChestRewards.fillFor(level, opened: opened)`; shows chest art (`ChestArt` fallback / `LottieRole.chestOpen`), a `FractionallySizedBox` progress bar with **no tween/animation** (width jumps to the `fill` fraction on rebuild), locked dim state with text "Chest unlocks at level 11"/"N levels to the chest", ready state text "Tap to open", and a `ValueKey('chest-tap')` tap target only when ready.
  - `_chestReady` (lines 105–108): `ChestRewards.isChestLevel(level) && profile.pendingChests > 0`. `_chestBob` controller (lines 63–97) repeats only while `_chestReady`; reduceMotion stops bob.
  - `_openChest` (lines 180–211): returns if not chest level or `pendingChests <= 0`; stops bob; tries `LottieRole.chestOpen` from `lottieCacheProvider` unless forced fallback; if Lottie composition exists plays one-shot and opens reward on `onCompleted`; else fallback runs `_open` scale animation (unless reduceMotion) then `_finishChestOpen`.
  - `_finishChestOpen` (lines 222–262): calls `economyService.openChest(level)` (idempotent grant `chest-<level>`, consumes pending chest, adds reward), plays `rewardClaimed` + `coinsEarned` events, shows `RewardDialog` with `+${reward.coins}` and `coinBurst`, then re-starts bob ("next bar starts right away"). Only coin amount is shown in the dialog; booster parts are not listed.
  - `SectionFeatureConfig` has `chest` unlock level 11 (`section_features.dart:33-37`) and `SectionFeatureConfig.newChipLevels = 3`: level 11–13 shows NEW chip; no chest-specific NEW chip widget is built in `_ChestCard` (chips are in `GamePage._featureRow`, not Complete).
- **Texts/evidence observed** with temporary `test/audit_chest_probe_test.dart` (deleted; `--update-goldens` produced screenshots, log `screens/audit_chest.log`):
  - level 5: texts `[A chest every 10 levels, Chest unlocks at level 11]`, tap target false.
  - level 12: `[A chest every 10 levels, 8 levels to the chest]`, no tap.
  - level 19: `[A chest every 10 levels, 1 level to the chest]`, no tap.
  - level 20 with `pendingChests: 1`: `[A chest every 10 levels, Tap to open]`, tap target true.
  - level 21: `[A chest every 10 levels, 9 levels to the chest]`, no tap.
- **Lottie assets**: `assets/lottie/chest_open.json` is missing; logs during screenshots show `[lottie] chest_open: using fallback (Unable to load asset...)`. `GameLottie` fallback `ChestArt` + `_open` scale animation is used today. `confetti_burst`/`sparkles` also missing per logs.

## 3. Root cause

- `_ChestCard` is inserted unconditionally in `LevelCompletePage` (`level_complete_page.dart:278-288`) and only dims when `ChestRewards.isLocked(level)` (<11), so levels 1–10 show the locked chest UI instead of hiding it.
- Progress is a static `FractionallySizedBox` width derived from `fillFor(level)` (`level_complete_page.dart:477-...`) with no `Tween`/`AnimationController` connected to fill changes; only the ready chest bobs (`_chestBob` starts only when `_chestReady`). Progress derives from the level number and `opened` flag, not from profile counters (`pendingChests`/`chestsOpened` only affect ready/opened state).
- Level 11–19 shows an "unlocking" bar even though no chest is given until 20; the feature starts at 11 as a preview.
- "Tap to open" calls `_openChest` only on chest levels with pending chest; Lottie `chest_open` asset is absent so fallback runs.

## 4. Evidence

- Level: **REPRODUCED** (widget capture/text + screenshots), code lines above. Log `screens/audit_chest.log`; screenshots generated at 420×900:
  - `screens/chest_level_5.png`, `chest_level_12.png`, `chest_level_19.png`, `chest_level_20.png`, `chest_level_21.png`
  - existing references `screens/complete_5_reference.png`, `complete_19_reference.png`, `complete_20_reference.png`.
- Lottie fallback log lines are in the probe run (chest_open missing).
- Images were generated but I cannot view them directly; the owner should view the PNGs.

## 5. What the fix would need

- Hide the entire chest card for levels 1–10 (`if (level >= firstChestLevel or chosen unlock) build _ChestCard`); keep layout spacing stable for remaining content. Decide whether Level Complete has no chest area at all on 1–10.
- Add a real progress animation: animate `_ChestCard` fill from the previous fraction (or 0) to the new `fillFor(level, opened)` with an `AnimationController`/`Tween` (share the existing controller or add one), respecting motion setting; after opening, animate down to 0 for next cycle. Compute progress from profile/level consistently and document source of truth.
- Decide the feature level: if chest UI only from level 11+, keep; if hidden until 20, update `SectionFeatureConfig`/`ChestRewards.featureLevel` and NEW chip behavior. Align with issue 12 request "levels 1–10 not shown; after 11 animation in progress".
- Fix open flow: guard double tap (`_opening`/`_leaving`), disable tap while opening; include all reward items in `RewardDialog` (coins removed per #5 → boosters; multi-item layout from #11); update grant/reward once.
- Provide or remove Lottie: either add `assets/lottie/chest_open.json` (and confetti/sparkles) to `pubspec.yaml`/assets, or remove Lottie role references and use the code-drawn `ChestArt` + scale fallback deliberately; test fallback path with forced fallback.
- Ensure `ChestRewards.fillFor` and `levelsToChest` texts match the chosen progress rule at 20 opened/21 (10 levels), and no chest card content overflows when hidden/animated at 360×640.

## 6. Rules and validations

- Levels 1–10: no chest card/text/tap target.
- Levels 11–19: chest card shown with progress; 12 shows 8 levels to chest, 19 shows 1; no tap.
- Level 20 with pending chest: full bar, bob + "Tap to open"; tap opens once, reward dialog shows full reward, consumes one pending chest, bar resets to 0 and text shows 10 levels; double tap does not open twice; leaving/re-entering shows opened state.
- Level 21: 0.1 bar, 9 levels to chest; 30 behaves as next chest.
- Progress change animates (unless motion disabled); no jump/no overflow; reduce-motion skips animation.
- Chest reward/grant idempotent; NEW chip level matches config; no coins shown after #5.

## 7. Tests to add

- Widget tests per range (5, 10, 11, 12, 19, 20, 21, 30) asserting chest card presence/absence, texts, tap target and bar fraction.
- Animation test: controller/tween runs from old to new fill after level complete/open; motion off jumps immediately.
- Open flow test: tap once opens, pendingChests decremented, `chest-<level>` grant recorded, dialog reward correct, double tap/second open returns AlreadyClaimed/LimitReached.
- Fallback test with `forceLottieFallbackProvider` true; golden screenshots at chosen sizes.

## 8. Risks and side effects

- Hiding chest on 1–10 changes Level Complete layout and existing golden/tests expecting locked chest at level 5; update them intentionally.
- Adding animation affects goldens (non-deterministic frames) — disable in tests or pump to final frame.
- Lottie asset addition increases app size; removing Lottie role touches cache/preload/tests.
- `featureLevel = 11` vs chest level 20 conflict affects `SectionFeatureConfig`, `isLocked`, NEW chip and `LevelCompletePage._ChestCard`; change together.

## 9. Open questions

- Should chest card be completely hidden on levels 1–10, or show nothing until level 11? Recommendation: hide completely until the chosen preview level (11 if kept).
- Should the progress bar animate on every Level Complete entry, or only when the level advances (e.g. after Continue)? Recommendation: animate when entering the screen from a level.
- Add real `chest_open` Lottie asset or keep code-drawn fallback? Recommendation: keep code-drawn fallback now (no asset exists) and remove dead Lottie role if no asset will be delivered.
