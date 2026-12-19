# 15 — Boosters at zero

## 1. What I reported (shortened)

Today a booster with count 0 can still be used. Reproduce and find why (allowEmpty flag? free-use chips? engine vs UI?). Trace exact gating code for each booster: Hint, Undo, Clear Decoys, Reveal, from button tap to engine call to inventory decrement. Also check: can a booster be used when it makes no sense (Clear Decoys when tray has no decoys, Reveal when no hidden clue, Undo with empty history, Hint on a solved board)? My new rule: when stock is 0 show a small green chip with an ad icon at the top-right corner of the booster button, and tapping it starts a rewarded ad immediately (no popup); after ad completes, booster is used automatically; if ad fails nothing happens except a short toast. Describe how existing `BoosterEmptyDialog`, `hint_ad_dialog` and free-use chips relate and what would be removed. Check double-tap and race cases (ad finishes after level left, restarted or lost while ad plays).

## 2. Current behavior

### Gating trace (UI → engine → inventory)

- **BoosterBar** (`lib/features/game/presentation/widgets/booster_bar.dart:74-145`): builds four `BoosterButton`s (hint, undo, clearDecoys, reveal). Locked state from `BoosterUnlockConfig.isLocked(kind, level)`; `onPressed` passed only if `allowEmptyTaps || count > 0 ? (onPressed ?? (){}) : null` (line 139). Game page passes `allowEmptyTaps: true` (`game_page.dart:674`), so **zero-count buttons stay enabled for all boosters**.
- **BoosterButton** (`shared_widgets/buttons/booster_button.dart:84-112`): `_enabled = !_locked && (count > 0 || allowEmpty || freeUse) && onPressed != null`; `_tappable = _locked || _enabled`; `_handleTap` plays tap and invokes `onLockedTap` if locked, else `onPressed`. Shows count badge, free-use green dot (`freeUse && !_locked`), NEW cap, lock pill. No green ad chip exists; there is no ad icon variant on the button. At zero with `allowEmpty=true`, count badge shows 0 with 45% opacity and the button is enabled.
- **Free-use chips**: green dot (`booster_button.dart:154-168`) marks `freeUse`; `GamePage` passes `freeHint: session.canUseFreeHint` and `freeClearDecoys: !profile.clearDecoysFreeUsed` (`game_page.dart:676-678`). The hint button uses this dot while the first hint is free (no inventory). Clear Decoys first-ever use is free and does not consume inventory (`_useBooster`: `freeClear = kind == clearDecoys && !profile.clearDecoysFreeUsed`; `count <=0 && !freeClear` check; `useClearDecoys(free: freeClear)`; marks `markClearDecoysFreeUsed` or consumes inventory).
- **`_useBooster(kind)`** (`game_page.dart:364-421`):
  - **Hint**: if `canUseFreeHint` → `controller.useHint()` free; else `showHintAdDialog` (popup "watch ad/not now") → rewarded `RewardPlacement.hint` → `controller.useHintAfterReward()`. **Never checks or decrements hint inventory** (retired; `EconomyService.consumeBooster(hint)` no-op).
  - **Undo/Clear/Reveal**: reads profile; for Clear computes `freeClear`; if `count <= 0 && !freeClear` → `showBoosterEmptyDialog(kind, onAcquired: () => _useBooster(kind))` and returns **without calling engine**. So zero-stock does not use the engine directly; it opens the dialog. After dialog ad +1 or buy, `onAcquired` recursively retries `_useBooster`, which then consumes inventory and runs.
  - Else `worked = switch(kind)` calls `controller.useUndo/useClearDecoys(free:freeClear)/useReveal` (and hint branch dead in this path). If `worked`: mark free used or `economyService.consumeBooster(kind)`, show toast `gameBoosterUsed`.
- **`BoosterEmptyDialog`** (`game/presentation/dialogs/booster_empty_dialog.dart`): title "No {booster} left"; body; buttons: "Watch ad · +1" (`_watchAd`: `_busy` guard, rewarded `RewardPlacement.boosterRefill`, on success `economyService.addBooster(kind, 1, grantId: 'ad-boost-<kind>-<millis>')`, pop, `onAcquired?.call()`; on fail toast `toastAdNotAvailable`), "Buy · {price} coins" (`_buy`: `buyBooster`, on success pop + onAcquired, on insufficient/LimitReached/AlreadyClaimed toast `toastNotEnoughCoins`), Close. Price hint=0; undo 50, clear 80, reveal 80. Note ads add booster then **use it via onAcquired**; buy likewise.
- **`hint_ad_dialog.dart`**: separate popup for post-free hint: Watch ad / Not now; closes then calls caller's `onWatchAd` which shows rewarded and applies hint. On fail toast `toastAdNotAvailable`.
- **Engine-level validity** (`level_engine` / `game_engine.dart`):
  - `undo`: rejects `nothingToUndo` when history empty (lines 273–284); no move/inventory inside engine.
  - `clearDecoys`: rejects `noDecoys` when removed == 0 (lines 340–365).
  - `reveal`: rejects `nothingHidden` when no unrevealed hidden; `unknownClue` for bad id (lines 368–401).
  - hint: `HintProvider.plan` returns null when game over or no cell can be hinted; `placeHint` rejects gameOver/outOfBounds/hole/hintDie/lockedCell/noDiceLeft; `hint(state)` rejects solved/noHintAvailable. Controller returns false and `_reject` plays rejection feedback/toast; **inventory is consumed only when `worked == true`** (`game_page.dart:408-419`), so a no-op engine call does not consume stock. UI still opens `BoosterEmptyDialog` before the engine when count is 0, even if the booster would be invalid (e.g. Undo at start with 0 stock → dialog offers ad, then engine still rejects; toast may then be rejection). Conversely, with count > 0 pressing Undo with empty history rejects and does not decrement.
  - Hint on a solved board: `useHint` checks `canUseFreeHint` (true if unused) then `_applyHint`: `HintProvider.plan` returns null for `state.isOver` → rejects `noHintAvailable`; returns false, no toast inventory.
- **Double-tap/races** (CODE-ONLY):
  - `BoosterEmptyDialog._busy` guards only its own `_watchAd`; `_buy` checks `_busy` too but doesn't set `_busy` around synchronous buy. `_watchAd` sets `_busy=true`, awaits ad; if dialog dismissed while ad plays, `if (!mounted) return;` leaves `_busy` irrelevant (disposed). `onAcquired` closure calls parent `_useBooster`; parent may have been disposed if level left/restarted during ad: `game_page.dart` `_useBooster` has no `mounted` check before profile read or after dequeue; `showBoosterEmptyDialog` uses context, and reward grant occurs in dialog's `_watchAd` after `if (!mounted) return`. If user leaves level and returns, state/controller may be a different session; the saved grant adds +1 booster but `onAcquired` is skipped if dialog unmounted (`if (!mounted) return` before addBooster? Actually `_watchAd` checks `if (!mounted) return;` immediately after await before addBooster, so if left, **no booster added and no use** — ad watched for nothing).
  - `BoosterButton` has press animation but no debounce; double tap on zero-stock button can open two dialogs (two `showBoosterEmptyDialog` futures) because no `_dialogOpen` flag in `game_page._useBooster`; each dialog's `_busy` is local. Double tap while a rewarded ad is showing: second dialog can appear, but ad service likely serializes? Not verified.
  - Restart/lose while ad plays: if dialog still mounted? Leaving/restarting replaces route or restarts controller; dialog route may close on dispose; `onAcquired` may run on stale controller. Not guarded in `_useBooster`.
  - `hint_ad_dialog` closes then uses parent context; if user leaves after close before ad completes, `if (!mounted) return` in game page callback prevents hint apply, but ad already watched (no reward).
- **Coins** are used in `BoosterEmptyDialog` price (`buttonBuyCoins`) and `EconomyService.buyBooster`; #5 removes these.

## 3. Root cause

`GamePage` passes `allowEmptyTaps: true` to `BoosterBar` (`game_page.dart:674`) and `BoosterButton` treats `allowEmpty` as enabled at count 0 (`booster_button.dart:84-90`). Instead of disabling or showing an ad chip, `_useBooster` opens the blocking `BoosterEmptyDialog` (`game_page.dart:395-402`) or `HintAdDialog` for hints. No green ad-icon chip exists in `BoosterButton`; the free-use indicator is a separate green dot (`booster_button.dart:154-168`). Hint inventory is retired and uses per-attempt free + ad dialog. Race guards in `_useBooster` are missing (`mounted`/session checks, dialog-open flag).

## 4. Evidence

- Level: **CODE-ONLY**. Existing widget tests cover some zero-stock/empty-dialog flows (baseline 1297 pass); no new runtime probe was created for #15. Source lines above.
- Related screenshots: `screens/game_11_chips_reference.png`, `screens/game_16_chip_reference.png` (free-use/NEW boosters on levels 11/16).

## 5. What the fix would need

- Replace `allowEmptyTaps`/`BoosterEmptyDialog`/`HintAdDialog` zero-stock flow with the requested rule in a single `_useBooster` path:
  - Stock > 0: run engine; on success decrement stock (or free-use rule); on engine rejection show feedback and do not decrement.
  - Stock == 0 (and not free-use): button shows a **small green chip with ad icon at top-right corner**; tap starts rewarded ad immediately with no popup; disable repeated taps during ad; on completion call engine and use booster automatically, then consume nothing (ad granted the use, or add 1 and use); on ad failure/close show short `toastAdNotAvailable` and do nothing.
- Decide free-use behavior under new 3/5/3/3 inventory: remove free-first-hint/free-first-clear dots or keep first use free (conflict with inventory; recommendation: no free-use dots once starter inventory is 3+, remove `freeHintUsed`/`clearDecoysFreeUsed` and save flags or migrate).
- Remove `showBoosterEmptyDialog`, `booster_empty_dialog.dart`, `hint_ad_dialog.dart`, `showHintAdDialog`, `allowEmptyTaps` flag (or keep deprecated only for tests) and their l10n keys (`dialogBoosterEmpty*`, `hintFreeUsed*`, `buttonBuyCoins`, `buttonWatchAdPlusOne`, prices) once coins are removed (#5); update all callers/tests.
- `BoosterButton` changes: add ad-chip decoration/icon at top-right when `count == 0 && !locked && !freeUse`; keep count 0 visible or show chip instead; ensure semantics label says "watch ad to use"; hit target is entire button or chip per decision; add lock/tutorial keys unaffected.
- Add validity pre-checks or rely on engine: for Clear with no decoys, Reveal with no hidden, Undo with empty history, Hint on solved board, decide whether to disable button (no ad chip) or let ad show then reject. Recommendation: disable with a subtle disabled look when engine would reject (`hasDecoys`, `hasHiddenClues`, history non-empty, not over) so no ad is wasted; keep engine reject as backstop.
- Add race guards: a single `_boosterAdInFlight` token/flag in GamePage, check `mounted`/`ref`/current session level and status after ad; ignore result if level restarted/left/lost; prevent double dialogs/taps; freeze booster buttons while ad showing (overlay ad covers screen anyway); ensure no reward granted if ad fails.
- Update `BoosterUnlockConfig`/free-use docs and tests.

## 6. Rules and validations

- Count 0 booster shows green ad chip top-right; tap opens rewarded ad immediately (no dialog); on completion booster is applied correctly (engine state changes, no inventory goes negative) and ad reward is not double-granted; ad fail/dismiss shows only toast and changes nothing.
- Count > 0 tap uses engine and decrements by 1 only on success; invalid use (no decoys, no hidden, empty history, solved board) does not decrement and gives existing rejection feedback; optionally disabled.
- No free use consumed/available when stock > 0 unless owner keeps a free allowance; free-use dot removed/kept per decision.
- Double tap opens one ad; leaving/restarting/losing during ad does not apply booster to wrong level/game and does not grant phantom inventory; mounted checks everywhere.
- Hint remains fixed/correct per #14; lock badges/unlock levels consistent; l10n and semantics for ad chip.

## 7. Tests to add

- Widget tests per booster at stock 0: green ad chip visible, tap starts rewarded ad (fake service), success applies booster, failure shows toast and no state change, no `BoosterEmptyDialog`/`HintAdDialog` appears.
- Tests for each invalid engine case with stock 0 and >0 (Undo empty history, Clear no decoys, Reveal no hidden, Hint solved): no decrement, no ad shown if disabled.
- Race tests: ad pending then level popped/restarted/lost; complete ad → state ignored; double-tap → one ad; mounted errors absent.
- Update/remove tests for `BoosterEmptyDialog`/`hint_ad_dialog`/`allowEmptyTaps`/prices; update toggle-free-dot tests/goldens.

## 8. Risks and side effects

- Removing free-first-hint/free-first-clear is a behavior change for new players; update docs and tests.
- Deleting dialogs and l10n keys touches many tests and goldens (`test/game`, `test/dialogs`, `test/pages`).
- Ad chip at top-right shares space with count badge/NEW cap/lock pill (`Positioned(right:-6, top:-6)` already used); must avoid overlap and hit-target confusion, especially for Clear/Reveal NEW levels.
- Waiting for ad completion then applying booster can fail if board state changed during ad (level lost? level doesn't progress while ad covers screen, but app pause/lifecycle could); engine re-check handles validity.
- Coins removal (#5) is prerequisite for the "Buy with coins" option; otherwise zero-stock has buy option conflict.

## 9. Open questions

- Should the green ad chip be the only zero-stock action (no buy option), as requested? Recommendation: yes, remove the empty dialog and buy option; purchases remain in shop packs.
- Keep any free-first-use dot for Clear Decoys / Hint? Recommendation: remove once starter inventory is 3+; first use just consumes stock.
- Should boosters that would do nothing (e.g. Reveal with no hidden) be disabled instead of offering an ad? Recommendation: disable and show existing reason/toast; don't spend an ad on a no-op.
