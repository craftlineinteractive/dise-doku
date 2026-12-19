# Conflicts and decisions

Each item: my request; the existing rule/decision it contradicts (file:line); options A/B/C with consequences; recommendation; **decision needed from the owner**. Evidence level is CODE/DOCS analysis unless noted.

## D1. Coins removal vs every coin source (issue 5)

- **Request**: Remove coins; keep Remove Ads, Unlimited hearts, Booster bundle, Clear Decoys pack, Reveal pack, Undo pack.
- **Existing**: Coins are the profile currency (`player_profile.dart` coins), pay for boosters (`game_economy_config.dart:14-22`), heart refill 90 (`:21`), and are earned on win/chest/daily/lucky spots (`level_score.dart`, `chest_rewards.dart:39-45`, `daily_reward_table.dart:22-32`, `lucky_spots.dart`). Three coin packs are sold (`product_catalog.dart:72-96`). Tests/goldens/docs depend on coins (~41 test files).
- **Options**:
  - A: Remove coins and all coin rewards; wins give nothing (or a small fixed booster at milestones), chests give boosters only, daily table uses boosters/hearts/chest, lucky spots give a booster/heart. Booster/heart refill costs become ads/unlimited only.
  - B: Keep coins as a hidden/internal value only for existing saves and convert to a one-time booster grant; no new coins earned/spent/sold.
  - C: Keep coins for some sinks (scope creep, contradicts request).
- **Recommendation**: A, with explicit replacement table approved (daily table in `11_daily_reward.md`; win = first completion gives 1 undo at milestones or nothing; chest gives boosters; lucky spots give 1 random booster or a heart; heart refill replaced by ad/unlimited per D4). For existing saves: drop `coins` silently pre-launch, tolerant parse.
- **Decision needed from the owner** (see final report numbered decisions).

## D2. Leaving a level costs a heart vs earlier free-leave rule (issue 10)

- **Request**: (a) lose heart on fail; (b) lose heart when leaving a level without finishing AFTER starting; (c) opening and going back without playing must not cost; (d) 30-min refill one-by-one; (e) heart chip opens watch-ad sheet; (f) 0 hearts in level offers watch-ad recovery.
- **Existing**: Only failure costs a heart (`game_page.dart:487` via `_handleLose`). Leave/back/Home/restart do not deduct (`game_page.dart:339-349, 286-293`); saved game stays (`oneMoveThenLeave hearts=1 saved=true`, REPRODUCED). Levels 1–10 have no move limit and free start (`tier_spec.dart:141-143`, `heart_rules.dart:135-137`). Direct `/game/:level` bypasses the gate (REPRODUCED). `HeartIndicator` has no tap. `LoseDialog` countdown hard-coded `'12:34'` (`lose_dialog.dart:150`).
- **Options** for (b):
  - A: Charge 1 heart when leaving a started level (first accepted action), keep saved game (resume later still possible only if heart available) or delete saved game.
  - B: Charge on leave and delete saved game (cleaner; abandoned attempt ends).
  - C: Charge only on app kill/restart, not back/Home.
- **Recommendation**: A with "started = first accepted player action persisted immediately"; charge once per attempt on back/Leave/Home/restart; keep saved game only if player resumes immediately (do not delete on leave? saved game of the same level resumes free via same-level exception, which would let leaving and returning avoid the second charge — so decide: charge on leave and keep saved with `heartCharged` flag; re-entering same saved game does not charge again). Simpler: B (delete saved game on charged leave). **Owner decides A vs B and whether app kill/process death charges on next launch.**
- Also decision: does restart mid-level cost a heart? Recommendation: yes, same as leave (warn in confirm).
- Also decision: does an ad heart move the 30-min timer? Current `addHeart` keeps timer unchanged (`heart_rules.dart:95-109`), reaching max clears; observed `nextRefillDeltaMs=0`. Recommendation: keep unchanged.
- Also decision: heart chip sheet everywhere vs `NoHeartsDialog`: chip opens lightweight "Watch ad to recover a heart" sheet (1 ad = 1 heart) on Home/Map/Game; in-level 0-heart Retry/Continue/direct-entry keeps `NoHeartsDialog` with watch-ad + start. Decide whether the chip sheet also replaces the 0-heart gate dialog. Recommendation: coexist.

## D3. What "started a level" means (issue 10)

- **Request**: leave without playing must be free; leave after playing must cost.
- **Existing**: No explicit started flag. Saved game is created on first accepted action/persist (`game_controller.dart` `_persist` only on actions/setTutorialFlags); opening level creates no save (REPRODUCED `saved=false`). `movesUsed` / placed dice inside saved game approximate started; tutorial flag changes can persist a saved game with 0 moves (`level1TutorialActive`/`clearDecoysTutorialActive`).
- **Options**:
  - A: Started = saved game exists with `movesUsed > 0` or any player action (place/move/remove/replace/hint/booster) recorded (`started` bool persisted immediately). Tutorial-only does not count.
  - B: Started = level screen opened (too strict, violates c).
  - C: Started = first die placed only (ignores moves/boosters).
- **Recommendation**: A, with `started` flag written immediately on first accepted action (not debounced) and tutorial overlay not counting. Heart charge uses this flag. Owner confirm.

## D4. Starting booster stock vs free-first-hint and retired hint inventory (issue 14)

- **Request**: start with **3 hints, 5 undo, 3 clear decoys, 3 reveal**.
- **Existing**: `GameEconomyConfig` has starter undo 3, clear 1, reveal 1, **no hint** (`game_economy_config.dart:8-11`); hint inventory retired from profile (`player_profile.dart:64-65, 370-381`); `EconomyService.addBooster/consumeBooster/buyBooster` no-op hint (`economy_service.dart:98,113,122,184`); hint is first-per-attempt free then rewarded ad (`game_page.dart:366-391`); Clear first-ever free flag (`profile.clearDecoysFreeUsed`).
- **Options**:
  - A: Add stored hint inventory (re-enable in profile/EconomyService), starter 3 hints / 5 undo / 3 clear / 3 reveal; remove free-first-hint/free-first-clear dots; hint at 0 uses ad chip (#15).
  - B: Keep no hint inventory and keep free-first-hint/ad; only change undo/clear/reveal starter counts (contradicts "3 hints").
  - C: Hybrid: 3 hints plus free first hint (effectively 4) — confusing.
- **Recommendation**: A (stored hint inventory with starter 3; remove both free-use flags `freeHintUsed`, `clearDecoysFreeUsed` after migration or keep tolerant). Schema v5 adds hint booster key / defaults. **Owner confirms retiring free-first-hint model.**

## D5. Undo from level 1 vs "levels 1–10 only hint" (issue 14)

- **Request**: levels 1–10 ONLY hint booster available; clear unlocks 11; reveal unlocks 16; starting undo 5.
- **Existing**: `BoosterUnlockConfig` undo = **1**, hint = 1, clear = **12**, reveal = 16 (`booster_unlock_config.dart:9-14`); `SectionFeatureConfig` clear = 12 (`section_features.dart:42-45`); generator has no undo restriction, so Undo is available in 1–10 today; hint first per attempt free.
- **Options**:
  - A: Strict request: levels 1–10 show only Hint (lock Undo/Clear/Reveal with lock badges/da `Lv11`/`Lv16`); undo stock 5 held for level 11+. Clear at 11, Reveal at 16.
  - B: Keep Undo from level 1 (levels 1–10 hint + undo), clear at 11/12, reveal at 16.
  - C: Hide locked boosters entirely in 1–10 instead of showing lock badges (changes layout/tutorials).
- **Recommendation**: A per request, but note Undo is a core recovery tool; if owner wants undo in 1–10 choose B. Clear at 11 to match tutorial request (change code 12→11). **Decision needed.**
- Related: Clear Decoys tutorial currently triggers at level 12 (`game_page.dart:295-303`); if unlock moves to 11, tutorial must move to 11 (or vice versa). Recommendation: unlock 11 + tutorial 11.
- Chest feature `section_features`/`ChestRewards.featureLevel` = 11 vs first chest level 20: decide whether chest UI starts at 11 as preview or 20; request #12 says hidden 1–10 and animation after 11 → keep 11 preview, hide 1–10.

## D6. Hint die fixed vs undo history (issue 14)

- **Request**: Hint places correct die in correct empty cell and that die becomes FIXED (cannot be moved); ask whether fixed hint counts as correct.
- **Existing**: `GameEngine.placeHint` (`game_engine.dart:216-267`) places `isHint: true`, spends no move, **clears undo history** (`clearHistory: true`), rejects moving/removing/replacing hint die (`RejectReason.hintDie` lines 75,105,143,188,194,352); win check `_allMatched` includes hint die value (`532-541`). So fixed + correct is already true. Hint provider may take a player die off board if tray stack empty; clears history so hint cannot be undone.
- **Options**: keep as is (recommended) vs allow undo to revert hint while keeping die fixed. Existing clear-history prevents undo-before-hint; owner likely fine. Confirm behavior when hint is placed on a cell with a wrong player die (returns die to tray, no move cost) and that hint counts as fixed for all win/score rules. No code conflict beyond finalizing inventory/cost.

## D7. Reveal rules for hidden clues (issue 14)

- **Request**: from level 16, some levels have **1 or 2** hidden "?" clues; they reveal themselves when correct dice are placed or when it is the last remaining one (propose precise rule = question); Reveal reveals instantly. Current hidden clues count/max 1, first at 29 in committed JSON; generator allows one from 16 with chances; Reveal flips one hidden per use (`revealAllHidden=false`); winning still requires hidden clue constraints (`_allMatched`) even unrevealed; no auto-reveal.
- **Options for auto-reveal**:
  - A: A hidden clue reveals when all *other visible* clues on its row/column line are satisfied or when the placed dice on its line already sum to its target? (Need exact; line target hidden, so "correct dice placed" = once the correct dice for that line are placed, the sum equals hidden target and it reveals).
  - B: Reveal when it is the last remaining hidden clue on the board and all visible clues match; or when its line sum matches (even if last).
  - C: No auto-reveal; only Reveal booster reveals (contradicts request).
- **Recommendation**: precise rule: an unrevealed hidden clue reveals automatically as soon as the dice currently on its line produce the exact target sum of that clue (i.e. placing correct dice reveals it), OR when all visible clues are matched and only hidden clues remain and the board matches the solution; Reveal reveals the chosen hidden instantly. Win still requires all clues (including hidden) satisfied; if a hidden clue's sum matches it auto-reveals so no "?" remains at win. If owner wants "when it was last" meaning last hidden clue remaining: reveal it when it is the only unrevealed hidden clue. Decide which conditions (any correct placement on line vs only exact full line).
- Hidden count distribution: 1–2 per level from 16; generator currently max 1, chance-based. Proposal: levels 16–20 guarantee 1; from 21 random 1–2 weighted by tier; regenerate all levels. **Owner decides exact distribution.**
- Reveal use: one clue per use vs all hidden (`RuleSet.revealAllHidden`). Request says "Reveal reveals it instantly"; with up to 2 hidden, decide one-per-use or all. Recommendation: reveal one hidden clue per use (player presses again for second) unless owner wants all; inventory 3 makes all-at-once maybe strong.

## D8. Interstitial after every level vs existing policy (issue 18)

- **Request**: interstitial after EVERY completed level from level 11, never 1–10.
- **Existing**: min level 5, 3 completed since last, 180 s gap, 5-min install grace, 8/day (`ads_config.dart:16-23`, `interstitial_policy.dart:21-48`); only at Level Complete leave; skipped when Continue at 0 hearts opens NoHeartsDialog.
- **Options**:
  - A: Literal: min level 11, remove `completedSince`, gap, grace, cap. Risks: policy/UX, repeated ads on quick levels.
  - B: Every 2nd completed level from 11 with 90–120 s gap and daily cap.
  - C (recommended): every level from 11 but keep 5-min install grace, 90–180 s min gap, daily cap and keep 180 s gap after rewarded ads. Avoids back-to-back/interstitial spam while satisfying most of request.
- **Recommendation**: **C**; if owner insists literal choose **A** and accept risks. Also decide NoHeartsDialog Continue path: skip interstitial (recommended) or show after heart recovery.

## D9. One forest theme vs Lucky Spots and section unlock (issue 1)

- **Request**: one forest map theme for all sections; list/deleting themes/decor; say whether Lucky Spots should stay (feature, not theme).
- **Existing**: 10 base themes × variants (`section_theme.dart:447-515`), 31 DecorKind, 10 GateStyle, MapLab; Lucky Spots 3/section reward coins (`lucky_spots.dart`) rely on `luckySpotsFound`; walk/unlock uses `mapSeenLevel`, `WalkTimeline`, unlock banner/jingle/confetti.
- **Options**:
  - A: Keep Lucky Spots as a map feature; if coins removed, reward becomes booster/heart; keep profile fields.
  - B: Remove Lucky Spots entirely (simplifies, but loses content and profile fields become dead; migration decision).
  - C: Keep Lucky Spots visual only, reward removed (bad player value).
- **Recommendation**: **A** (keep feature, change reward per D1). Keep walk + section unlock moment; simplify only theme-specific gate/banner art to forest. Owner decides.

## D10. Reduce motion removal vs accessibility (issue 20)

- **Request**: remove Reduce motion setting; follow system "remove animations" (`MediaQuery.disableAnimations`)?
- **Existing**: persisted `SettingsState.reduceMotion` (`settings_state.dart:9-49`) read in ~14 lib files (map, Lottie policy, GameDialog, chest, Home, Shop, Daily, GamePage, AppGameEvents, dev labs) and ~14 test files; `MediaQuery.disableAnimations` used nowhere (grep 0).
- **Options**:
  - A: Remove setting and all reads; use `MediaQuery.disableAnimationsOf(context)`/platform accessibility everywhere; old `reduceMotion:true` saved value ignored.
  - B: Keep field as hidden override / migrate old true into something (no UI) — complexity.
  - C: Use both: system flag OR old saved true (preserves old preference but keeps field/schema).
- **Recommendation**: **A**. Check iOS "Reduce Motion" maps to `disableAnimations`; ensure non-widget consumers (AppGameEvents provider, etc.) get platform `accessibilityFeatures.disableAnimations` and react. Owner confirm old saved values are ignored.

## D11. Rate popup vs store policy (issue 19)

- **Request**: after level 16 show rate popup; tapping any star opens Play Store page.
- **Existing**: no package/Play Core review API, Settings Rate is toast (`settings_page.dart:165-172`), no profile fields; schema v4.
- **Policy facts**: official in-app review API has unpublished time-bound quota, may show nothing, never tells whether user reviewed or dialog shown, not testable on normal emulator/device (internal track only), Google says don't attach API to a CTA button (send users to store listing instead); Apple system prompt max 3/365 days, can be disabled. Google Play policy forbids incentives and rating gating (do not ask low raters for private feedback instead of store; consistent prompt). "Tap any star opens store" is compliant **if** all 1–5 stars go to store and there is no filter/incentive.
- **Options**:
  - A: Custom 5-star popup; any star opens store listing (`url_launcher` or `in_app_review.openStoreListing`); Later/Never; profile fields; testable.
  - B: Official `in_app_review.requestReview()` after level 16 (no custom stars, no guaranteed dialog, no rating knowledge; star opening store not possible via API).
  - C: Bespoke 1–3 star private feedback + 4–5 star store redirect — **violates policy**, do not use.
- **Recommendation**: **A**; Settings Rate opens store listing directly. Trigger after level 16 first completion; snooze 7 days + 5 levels; max 3 lifetime; never during ads/tutorials; schema v5 fields (`ratePromptLastShownUtcMillis`, `ratePromptCount`, `ratePromptNever`, maybe `ratePromptStoreOpened`); iOS uses App Store listing URL. Owner decides timing/caps and custom vs official.

## D12. Heart chip tap everywhere vs NoHeartsDialog (issue 10)

- **Request**: tapping heart chip anywhere opens sheet "Watch ad to recover a heart" (1 ad = 1 heart); in a level at 0 hearts show watch-ad to recover and continue.
- **Existing**: HeartIndicator no tap on Home/Game/Map (`heart_indicator.dart`); NoHeartsDialog handles 0 hearts start/continue with watch ad, 90-coin refill, unlimited button; LoseDialog Retry/Continue paths.
- **Options**:
  - A: Heart chip tap opens a sheet on every screen with live countdown, watch-ad button, refill (non-coin) and unlimited link; NoHeartsDialog stays for starting/continuing a level at 0 hearts (recommended).
  - B: Unify everything into NoHeartsDialog (chip opens same dialog) — simpler one UI but different copy/semantics on Home vs in-level.
  - C: Chip only works when hearts < 5; at full hearts toast/no-op.
- **Recommendation**: A; chip sheet "Watch ad to recover a heart" one ad = one heart; disable/label when hearts full or unlimited. Decide whether full hearts chip should still open sheet (no ad possible) or do nothing/toast (recommended: toast "Hearts are full").

## D13. Regenerated levels vs saved games in progress and bestStars (issue 14)

- **Request**: regenerate ALL 10000 levels for new booster/hidden/decoy rules.
- **Existing**: level data in `assets/levels/section_*.json` deterministic; saves store `currentLevel`, `highestCompleted`, `bestStars` (LevelStarsCodec), and `game_in_progress` includes full `LevelDefinition` JSON after first action/tutorial flag (`game_controller.dart` save schema v3). Regeneration changes level contents/clues while numbers stay 1–10000.
- **Options**:
  - A: Pre-launch reset: regenerate, reset tester profiles/bestStars/in-progress (or bump a content version causing one-time reset); production launch starts fresh.
  - B: Keep bestStars by level number (levels may be different difficulty), keep in-progress saved old level until finished (old rules/solution still valid for that attempt because full level JSON stored).
  - C: Migrate/convert stars (not meaningful) or reset only in-progress.
- **Recommendation**: **A** for launch/testers: add content/save version (or bump schema) and reset progression + in-progress once after regeneration; document that level numbers remain stable for future. If this must ship as update to real players later, accept B for old in-progress and keep stars by number with a note. Owner decides reset vs preserve.
- Also: `freeHintUsed`/`clearDecoysFreeUsed` saved fields removal/keep tolerant in in-progress and profile.

## D14. Chest feature level 11 vs chest grant level 20 (issue 12)

- **Request**: levels 1–10 no chest UI; after level 11 chest has animation in progress; describe 11–19/20/30; "Tap to open"; relation to NEW chip and `SectionFeatureConfig` (chest unlock level 11).
- **Existing**: `ChestRewards.featureLevel = 11`, `firstChestLevel = 20`; `_ChestCard` always built (locked <11); `SectionFeatureConfig` chest unlock 11 with NEW chip levels 11–13; chest level 20/30 etc. Request confirms preview at 11 and hidden 1–10, but decide whether "chest unlocks at level 11" text is misleading because first chest is 20.
- **Options**: A: keep feature preview from 11 with progress bar and text "Next chest at level 20" / "9 levels to chest"; hide 1–10. B: move feature to 20 (no chest UI 11–19) — contradicts request "after level 11 animation". C: show chest at 11 with a different "unlock preview" but first grant at 20.
- **Recommendation**: **A** (keep featureLevel 11, hide 1–10, add tween animation, keep first chest grant 20). Owner confirm.

## D15. Obsolete coin pack purchases vs remaining store products (issue 5/17)

- **Request**: Only Remove Ads, Unlimited hearts, Booster bundle, Clear Decoys pack, Reveal pack, Undo pack stay.
- **Existing**: Coin packs `coins_500/1500/4000` in catalog and store docs; purchases restore/grant maps by product id (`PGS` switch); existing purchases may be pending/restored.
- **Options**: A: remove IDs from catalog; `restore` ignores unknown/obsolete IDs and does not grant coins; remove products from store consoles; pre-launch testers with saved coins just lose them. B: keep hidden legacy handling: restore of coin pack grants a replacement booster bundle once. C: keep coin packs selling (contradicts).
- **Recommendation**: A; document obsolete IDs in store setup doc, ensure restore skips gracefully (already skips specs not found? verify `productSpecById` null handling), no coin fallback. Owner decides whether any pre-launch test purchases need replacement.

## D16. Settings one section vs Reset progress / Rate / version links layout (issue 20)

- **Request**: ONE settings section (no separate cards); Privacy & Terms as two small underlined links at very bottom below version label; remove Reduce motion.
- **Existing**: two `GamePanel`s; Reset button + version outside panels (`settings_page.dart:77-211`); Privacy/Terms as rows with placeholder InfoDialogs; Rate toast; no Credits entry.
- **Options**: A: single `GamePanel` with all rows (Music/SFX/Haptics/Language/Restore/Privacy options if required/Rate?), Reset danger button below panel, version label below, two links below version (bottom). B: Reset inside panel as last row; version/links bottom. C: hide Rate entirely.
- **Recommendation**: A; keep Privacy options conditional inside panel; decide Rate row (D11) and Reset placement. Also decide whether version label stays ("DiceDoku v1.0.0 (mock)" needs real version). Owner confirm.
