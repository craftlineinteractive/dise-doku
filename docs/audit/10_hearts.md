# 10 — Hearts rules

## 1. What I reported (shortened)

Trace the heart system end to end and compare with MY RULES: (a) heart lost when player fails a level; (b) heart also lost when player leaves a level without finishing AFTER having started playing; (c) opening a level and going back without playing must not cost a heart; (d) each lost heart refills after 30 minutes (one by one); (e) tapping the heart chip anywhere opens a sheet "Watch ad to recover a heart" (one ad = one heart); (f) when in a level and no heart left, show watch-ad option to recover a heart and continue. For each rule say what code does with file/line, including: lose deduction, Home/restart/back/app kill/process death mid-level, what "started" means, saved game, levels 1–10, unlimited hearts, heart chip tap on each screen, 0 hearts Retry/Continue, countdown, sync/clock rollback, refill when app closed, ad heart vs timer. Reproduce each flow with existing persistence harness and fake clock, record table: scenario → expected → actual; mark where rule needs decision.

## 2. Current behavior

### Core rules (`lib/features/hearts/domain/heart_rules.dart`)

- `sync(state, nowUtc)` (lines 11–77): clock rollback (`now < lastSeen`) returns state unchanged (no grant, timer kept, lastSeen kept). Unlimited active: timer frozen, normalized to `unlimitedUntil + remainingRemaining`; count clamped. After unlimited expires: clears window; count ≥ max clears timer; null timer → `now + 30 min`; elapsed refills one per 30 minutes (`due = 1 + elapsed ~/ interval`), capped at 5, remainder moves timer by `due * interval`. Max hearts clears timer.
- `loseHeart(state, now)` (lines 81–93): no-op if unlimited or count ≤ 0; decrements count; sets timer only if null (`next = next ?? now + 30min`); lastSeen = max(lastSeen, now).
- `addHeart(state, now, amount)` (lines 95–109): count capped at 5; if count reaches max, timer = null; else timer `??= now + 30min` (so an ad heart **does not move an existing refill timer**; if it reaches max, the timer is cleared).
- `refillAll` (lines 112–120): count = 5, timer null.
- `canStartLevel(state, level, now)` (lines 135–139): `level < 11` always true; unlimited true; else `count > 0`.
- `timeToNext` / `formatCountdown`: null when full/unlimited; mm:ss Western digits.

Config: `GameEconomyConfig.maxHearts = 5`, `heartRefillInterval = 30 min`, `heartRefillPrice = 90` coins, `firstHeartLevel = 11` (`game_economy_config.dart:18-30`).

### Controllers and UI

- `HeartsController` (`hearts_controller.dart`): every mutation syncs first then commits/flushes profile. `loseHeart()` line 46–50; `addHeart({amount, grantId})` lines 54–82 records grant id in `recentGrants`; `refundHeart(grantId)` lines 86–103; `refillAll`; `canStartLevel`.
- `HeartTicker` (same file, below): ticks once per second while widgets listen and app foreground; syncs on resume.
- **Start gate** `startLevelWithHeartGate` (`level_start_gate.dart:15-39`): Home PLAY and Map play button use it. Allows if `canStartLevel` OR a saved non-over game on the same level; else `showNoHeartsDialog`.
- **Direct route** `/game/:level` (`app_router.dart`) builds `GamePage` directly, **no heart gate**, so deep link/direct navigation loads level 11+ at 0 hearts.
- **Heart loss**: only `GamePage._handleLose` (`game_page.dart:479-492`) calls `heartsProvider.notifier.loseHeart()` when `GameStatus.lost` (moves run out; only levels ≥ 11 have a move limit, so losing is possible only from level 11). It then deletes saved game and flushes.
- **Leave/back/restart**: `_confirmLeave` (`game_page.dart:339-349`) confirms leave, plays whoosh, calls `context.backOrHome()`, no heart deduction. `_restart` (`game_page.dart:286-293`) cancels drag, resets `_loseHandled`, calls controller restart (fresh game) with no heart check/deduction; a saved game is deleted on restart without cost. Home/back do not deduct. App pause flushes profile (`game_page.dart:149-155`); saved game in progress is kept via debounced save on actions (`game_controller.dart` `_persist`). App kill keeps latest debounced save; no "started" flag is stored except saved-game existence and `movesUsed` inside saved game.
- **Lose dialog**: `LoseDialog` shown non-dismissible after loss (`game_page.dart:495-515`): Retry (`_retry` checks heart gate); Watch ad +3 moves (`_watchExtraMoves`, refunds lost heart once per attempt using grant `extra-moves-<level>-<attemptId>`); Home. Heart countdown displayed is a **hard-coded `'12:34'`** placeholder (`lose_dialog.dart:150`, `context.l10n.homeNextHeartIn('12:34')`).
- **Retry at 0 hearts**: `_retry` (`game_page.dart:468-477`) checks `HeartRules.canStartLevel`; if false opens `showNoHeartsDialog` with `onStart: _restart`; otherwise restarts (no heart is charged on restart after a loss because the loss already took one).
- **NoHeartsDialog** (`shared_widgets/dialogs/no_hearts_dialog.dart`): live dialog counts down (`HeartTicker`), shows `GameButton.watchAd` → `_watchAd` calls rewarded `RewardPlacement` (rewardedAdService) and `addHeart(grantId: 'ad-heart-$millis')`; shows `noHeartsRefill(90)` → `refillHeartsWithCoins`; shows Unlimited hearts button → opens shop special `unlimited_hearts_24h` (`AppRoutes.shopFor(tab:'special', product:'unlimited_hearts_24h')`, line 191); if `canStart` becomes true shows PLAY/start button. `_busy` guards only the ad tap (lines 157–165); no guard for concurrent coin refill/unlimited navigation? `_busy` not checked in `_refill`.
- **Heart chip**: `HeartIndicator` (`shared_widgets/indicators/heart_indicator.dart`) has **no onTap, no GestureDetector**; Home top bar shows it (`home_page.dart:126-133`), Game HUD `_HeartsChip` no gesture; Map header shows it (`level_map_page.dart` header). Tapping heart chip does nothing on any screen.
- **Unlimited hearts**: `HeartState.unlimitedUntilUtc`; `loseHeart` no-op; `canStartLevel` true; HUD shows ∞ (`heart_indicator.dart`); NoHeartsDialog never blocks; timer frozen/normalized in `sync`. Entitlement product `unlimited_hearts_24h` grants 24 h via `PurchaseGrantService` (`UnlimitedHeartsReward`).
- **Levels 1–10**: `canStartLevel` always true; moveLimit null (`tier_spec.dart:141-143`); `loseHeart` cannot trigger because no move limit; hearts are not consumed.

## 3. Root cause

- No rule exists for charging a heart when leaving a started level: the only `loseHeart()` call is in `_handleLose` (`game_page.dart:487`); `_confirmLeave`, back, Home, restart and app kill never call it.
- `HeartIndicator` is a pure display (`heart_indicator.dart`), so requirement (e) cannot work anywhere.
- `startLevelWithHeartGate` is only called by Home PLAY and Map play (`level_start_gate.dart`), while `/game/:level` route opens `GamePage` directly, bypassing the gate (requirement f and level-start validation gap).
- Remove/leave/restart do not flush or charge consistently, so "started" has no stored definition.

## 4. Evidence

- Level: **REPRODUCED** with temporary `test/audit_hearts_probe_test.dart` (deleted), fake clock, fake/in-memory profile. Log `screens/audit_hearts.log`.
- Probe outcomes:
  - `openNoMove afterLeave hearts=1 saved=false heartsProvider=1` — opening level 11 at 1 heart without placing a die, then back + Leave: heart count unchanged (1), no saved game.
  - `oneMoveThenLeave hearts=1 saved=true savedBoardStillThere={... dice:[{r:2,c:0,v:4}], movesUsed:1, status:playing ...}` — one placement then back + Leave: heart still 1, saved game remains and resumes.
  - `directGame11AtZero loaded=true hearts=0 noHeartsDialog=false` — direct `/game/11` with 0 hearts loads the board, no gate dialog.
  - `tapHomeChip sheets=0 noHeartsDialog=false playStillVisible=true` — tapping Home heart indicator opens nothing.
  - `homePlayAtZero noHeartsDialog=true watchAd=true refillCoins=true` — at 0 hearts Home PLAY opens dialog with Watch ad and 90-coin refill.
  - `adHeart count=2to3 nextRefillDeltaMs=0 whenReachesMaxNext=null` — ad heart at 2 hearts keeps the same refill deadline; reaching max clears timer.
- Existing automated coverage: `test/hearts/heart_rules_test.dart` (sync, remainder, rollback, unlimited freeze); `integration_test/persistence_flow_test.dart` c: losing a heart stays lost after restart; `test/pages/persistence_test.dart` reset progress keeps settings, Home reads saved coins/hearts. Those tests were part of the baseline 1297 pass.

### Scenario table (rule → actual)

| Scenario | Expected (my rule) | Actual today | Decision? |
|---|---|---|---|
| Fail a level (moves run out, ≥11) | Lose 1 heart | **Loses 1 heart** (`game_page.dart:487`) | no |
| Fail level 1–10 | No heart (no moves limit) | Cannot fail; no heart | no |
| Open level 11 at 1 heart, place nothing, back + Leave | No heart lost (c) | No heart lost; no save (`REPRODUCED`) | no |
| Open level 11, make one move, back + Leave | Lose 1 heart (b "started") | **No heart lost**, saved game stays (`REPRODUCED`) | **yes**: define "started" |
| Open level 11, one move, app background/kill | ? (b? app kill) | No heart lost; latest debounced save persists (CODE-ONLY) | **yes**: kill/process death |
| Restart during level (after moves) | ? (leave without finishing) | No heart lost; fresh board, saved game deleted | **yes** |
| Leave immediately after level opens (level 11, 0 hearts via direct route) | Cannot open without heart or show watch-ad | Opens via `/game/11` direct (bypass) | no (bug) |
| 0 hearts, Home PLAY | Show watch-ad option to recover and continue | NoHeartsDialog with Watch ad, 90-coin refill, Unlimited; after ad/refill/start button starts | no |
| 0 hearts, Retry in LoseDialog | Show watch-ad option | `_retry` → NoHeartsDialog | no |
| 0 hearts, Continue on Level Complete | Show watch-ad option | `_continue` → NoHeartsDialog before interstitial | no |
| Heart lost at 5 | Next refill 30 min later, one by one | `loseHeart` sets timer `now+30min`; `sync` adds 1 per 30 min, remainder preserved | no |
| Ad heart while 2 hearts, timer running | One ad = one heart; rule does not say timer moves | Heart +1; existing timer unchanged (`REPRODUCED`); reaching 5 clears timer | **yes**: should ad change timer? |
| Full hearts + ad | Not offered when not needed | `NoHeartsDialog` not shown at full hearts; generic add would clear timer | no |
| App closed 65 min with 2 hearts | Refill to 4 hearts (2 intervals), next at 90 min | `sync` on resume grants 2, remainder preserved | no |
| Clock moved back | No free heart, timer kept | `sync` returns state unchanged | no |
| Unlimited hearts active, fail/leave | No heart loss | `loseHeart` no-op; canStart always; ∞ shown | no |
| Unlimited expires while closed | Normal refill resumes at expiry | `sync` normalizes timer from expiry, clears window | no |
| Tap heart chip on Home/Map/Game | Open "Watch ad to recover a heart" sheet (1 ad = 1 heart) | **Nothing happens** (no tap handler) | **yes** detail: all screens? |
| Level lost, +3 moves ad | Refund heart once (tested earlier) | `_refundHeart` once per attempt via grant; persists | no |
| Lose dialog countdown | Real countdown to next heart | Hard-coded `'12:34'` placeholder (`lose_dialog.dart:150`) | no (bug in extra) |
| Direct `/game/level` at 0 hearts | Gate or watch-ad | Loads board (`REPRODUCED`) | no (bug) |

## 5. What the fix would need

- Define "started": recommended = first accepted player action (place/move/remove/replace or hint/booster use) persisted on the in-progress game (`movesUsed > 0` or a `started` flag written immediately). Decide whether app kill/restart costs a heart.
- Implement heart charge on leave in one place: when leaving a level (back/Leave, Home, restart, maybe app kill) and the saved game is started and not over, call `loseHeart()` once; delete or keep saved game per decision; guard idempotency with a per-attempt flag/grant so double back/confirm cannot charge twice.
- Make direct `/game/:level` go through the same gate or redirect to Home/Map when no heart (or use a router redirect/guard in `GamePage.initState` before loading).
- Add an onTap to `HeartIndicator` wherever shown (Home, Map header, Game HUD) or wrap chips at screen level; open a sheet with "Watch ad to recover a heart" (1 rewarded ad = 1 heart) using `addHeart(grantId)`, live countdown and refill option; keep existing NoHeartsDialog for in-game 0 hearts.
- Align rule (f): when player is in a level with 0 hearts (e.g. after loss Retry or entering with 0), show watch-ad recover-and-continue option; ensure it covers Retry/LoseDialog and direct entry.
- Fix LoseDialog countdown text to use real `HeartRules.timeToNext` (with ticker) instead of `'12:34'`.
- Update `HeartState`/profile schema if a `started` flag is stored; reset on new attempt.
- Align with coin removal (#5) for the 90-coin refill: remove or replace with ad/unlimited.
- Keep levels 1–10 free, unlimited hearts behavior, sync/rollback rules unchanged.

## 6. Rules and validations

- (a) failing a level ≥11 costs exactly one heart; (b) leaving a started level costs exactly one heart, once; (c) opening and leaving without a move costs 0 and leaves no started save; (d) refill is 30 min per heart, one by one, remainder preserved, works while app closed, clock rollback grants nothing; (e) tapping heart chip opens the watch-ad sheet from every screen that shows it; one completed ad grants one heart, no duplicate grant on double tap or dismissed ad; (f) 0 hearts in a level offers watch-ad recovery.
- Unlimited hearts never consume hearts and display ∞; levels 1–10 never cost a heart; +3 moves refund still grants once; no negative hearts; direct route cannot bypass gate; grace: replaying an already-started saved game resumes without charging.
- Saving: leaving after one move with a charged heart saves/deletes saved game consistently and flushes before navigation.
- Countdown text is real and ticks; resets to full hides timer.

## 7. Tests to add

- Widget/integration with fake clock: open level 11 (1 heart) → leave with 0 moves → 1 heart; leave after 1 move → 0 hearts (and saved-game policy tested); Home/restart/back each charged once; double confirm charge once; app pause/kill simulated via controller save.
- Direct `/game/11` at 0 hearts test.
- Heart chip tap on Home/Map/Game opens sheet; watch ad success/failure/dismiss; double-tap ad once; grant id idempotent; timer unchanged/cleared as decided.
- Retry at 0 hearts; Continue at 0 hearts; LoseDialog real countdown after pump.
- Re-run existing `heart_rules_test` cases plus limit edges (max 5, rollback, unlimited freeze/expiry).

## 8. Risks and side effects

- Charging on leave can double-charge through `_confirmLeave` + route pop or Level Complete flow; needs a single idempotent guard.
- Player can lose heart on app kill if "kill = leave"; this could feel unfair and needs decision; backgrounding during an ad/tutorial must not charge.
- Adding taps to `HeartIndicator` changes many screen widgets and tests/goldens; nested gestures inside HUD/Home top bar need hit testing.
- Removing coins (issue 5) affects NoHeartsDialog refill; issue 10 and 5 should be implemented together or NoHeartsDialog has a temporary state.
- New profile field requires schema handling (bundle with issue 19 bump).

## 9. Open questions

- (b) What exactly counts as "started"? Recommendation: first accepted action; opening/scrolling/tutorial only = not started.
- Does app kill/process death count as leaving a started level (lose heart)? Recommendation: yes, on next launch detect a saved started game and charge once, or keep free for now — owner decision.
- Does restart in the middle of a started level cost a heart? Recommendation: yes, same as leave (or warn in confirm dialog).
- Should an ad-granted heart move the 30-minute timer? Recommendation: keep the timer unchanged (it already works that way) and do not start a new timer if full.
- Should the heart chip sheet replace `NoHeartsDialog` or coexist? Recommendation: chip opens a lightweight watch-ad sheet; NoHeartsDialog stays for starting/continuing a level at 0 hearts.
