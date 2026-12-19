# Validation matrix (issue 17)

Legend: **OK** = check exists and behaves as expected; **MISSING** = no check; **WRONG** = check exists but behavior differs from the requested rule; **INFO** = behavior documented but needs owner decision. Every row states the check location or "no check". Evidence level is **CODE-ONLY** unless marked REPRODUCED. Paths are relative to the project root. `GE` = `lib/features/game/domain/engine/game_engine.dart`, `GC` = `lib/features/game/application/game_controller.dart`, `GP` = `lib/features/game/presentation/pages/game_page.dart`, `LCP` = `lib/features/game/presentation/pages/level_complete_page.dart`, `Econ` = `lib/features/profile/application/economy_service.dart`, `PGS` = `lib/core/purchases/purchase_grant_service.dart`, `PS` = `lib/core/purchases/purchase_service.dart`, `AR` = `lib/core/routing/app_router.dart`, `AN` = `lib/core/routing/app_navigation.dart`, `H` = `lib/features/hearts/domain/heart_rules.dart`, `HC` = `lib/features/hearts/application/hearts_controller.dart`, `DR` = `lib/features/rewards/domain/daily_reward_rules.dart`, `DC` = `lib/features/rewards/application/daily_reward_controller.dart`, `CR` = `lib/features/rewards/data/chest_rewards.dart`, `SP` = `lib/features/settings/presentation/pages/settings_page.dart`.

## A. Engine actions

| Action | Precondition | Result today | Check location | Status / finding |
|---|---|---|---|---|
| Place from tray | Game over | Rejected `gameOver` | `GE:41` | OK |
| Place from tray | Tray stack empty / wrong `isDecoy` | Rejected `noDiceLeft` | `GE:46-48`, `GE:50`, `game_state.dart` tray rule | OK |
| Place from tray | Out of moves (limited) | Rejected `outOfMoves` | `GE:49-50` | OK |
| Place from tray | Unlimited moves (`moveLimit == null`) | Allowed; `movesLeft == null`; lose disabled | `GE:50` (`_isOutOfMoves` null → false), `GE:525` | OK |
| Place from tray | Hole / out of bounds | Rejected `hole` / `outOfBounds` | `GE:135-137` | OK |
| Replace on occupied cell | Cell has locked die | Rejected `lockedCell` | `GE:144-145` | OK |
| Replace | Cell has hint die | Rejected `hintDie` | `GE:143` | OK |
| Replace | Old die or new die stock empty | Rejected `noDiceLeft` | `GE:147-151` | OK |
| Replace | Out of moves | Rejected `outOfMoves` | `GE:154` | OK |
| Move die | No die at source | Rejected `emptyCell` | `GE:75,187` | OK |
| Move die | Source or target hint/locked | Rejected `hintDie` / `lockedDie` / `lockedCell` | `GE:75-78`, `GE:188-197` | OK |
| Move die | Out of moves | Rejected `outOfMoves` | `GE:83-84`, `GE:200` | OK |
| Remove to tray | Empty cell / over / hint / locked | Rejected `emptyCell` / `gameOver` / `hintDie` / `lockedDie` | `GE:101-107` | OK |
| Remove | Out of moves | Rejected `outOfMoves` | `GE:109-110` | OK |
| Undo | Empty history | Rejected `nothingToUndo` | `GE:274-276` | OK |
| Undo | History present | Restores snapshot; `undoRefundsMove` decides move count | `GE:278-299` | OK |
| Hint (engine `placeHint`) | Game over / out of bounds / hole | Rejected | `GE:225-231` | OK |
| Hint | Existing fixed/locked/hint on target | Rejected `hintDie`/`lockedCell`/`hintCell` (existing.isFixed) | `GE:233-240` | OK |
| Hint | No tray die and no player die of value | Rejected `noDiceLeft` | `GE:255-260` | OK |
| Hint | Solved board | `HintProvider.plan` null → controller rejects `noHintAvailable`; engine `hint` also rejects | `hint_provider.dart` (`state.isOver`), `GC:466-491`, `GE:322-338` | OK (no stock consumed) |
| Hint | Stock 0 (inventory retired; UI free/ad flow) | Free first per attempt, ad later; no inventory check | `GP:366-391` | **decision/conflict** #14 |
| Clear Decoys | No decoys on board or tray | Rejected `noDecoys`; stock not consumed | `GE:352-353`, `GC:528-547`, `GP:408-418` | OK |
| Clear Decoys | Stock 0 and not free-first-ever | `BoosterEmptyDialog` opened, engine not called | `GP:395-402` | **WRONG** vs #15 (should show ad chip) |
| Clear Decoys | Decoys removed | Removes them, no move, clears history; stock consumed once only on success | `GE:340-365`, `GP:406-418` | OK |
| Reveal | No hidden unrevealed clue | Rejected `nothingHidden` | `GE:372-375` | OK |
| Reveal | Unknown clueId | Rejected `unknownClue` | `GE:380-383` | OK |
| Reveal | One hidden (default `revealAllHidden=false`) | Reveals first/selected hidden only | `GE:384-401`, `rule_set.dart:15` | OK per old rule; request says suggest rule #14 |
| Reveal | Stock 0 | Empty dialog before engine | `GP:395-402` | **WRONG** vs #15 |
| Reveal | Already revealed clue | `nothingHidden`; no stock consumed | `GE:372-375`, `GP:410` | OK |
| Add moves | Not lost / no limit / n ≤ 0 | Rejected `cannotAddMoves` | `GE:302-313` | OK |
| Add moves | Lost with move limit, once per attempt | `bonusMoves += 3`, status playing, clears history; UI refunds heart once via grant | `GE:304-313`, `GC` `useExtraMoves` (`extraMovesUsed`), `GP:495-515` | OK |
| Two player actions where one wins | After first, state won | `_withStatus` sets won; subsequent actions reject `gameOver` | `GE:519-530`, `GE:41,71,101,133,176,225` | OK |

## B. Booster UI inventory/stock

| Action | Precondition | Result today | Check location | Status / finding |
|---|---|---|---|---|
| Tap Undo with stock 0 | `allowEmptyTaps: true` | Opens `BoosterEmptyDialog` | `GP:674,395-402`; `booster_button.dart:84-112` | **MISSING/WRONG** (#15) |
| Tap any booster with stock 0 | Engine would reject (e.g. Clear no decoys) | Dialog appears before validity check; ad can be watched then engine rejects | `GP:395-402` then `GC` | **MISSING** pre-check (minor) |
| Tap booster with stock > 0 but invalid state | Undo empty history / clear no decoys / reveal no hidden | Engine rejects, stock unchanged, rejection feedback | `GC:499-561`, `GP:408-419` | OK |
| Double tap zero-stock booster | Two taps before first dialog renders | Two `showBoosterEmptyDialog` calls possible; no `_dialogOpen` flag in `GP` | `GP:364-421` | **MISSING** single-flight guard (major #15) |
| Ad pending, level left/restarted/lost | Board changed while ad plays | Dialog `_watchAd` checks `!mounted` after await; no session token in `_useBooster`; `onAcquired` can target stale controller | `booster_empty_dialog.dart:69-97`, `GP:395-421` | **MISSING** race guard (major #15) |
| Hint ad pending, screen left | `mounted` false after await | Hint not applied; ad watched with no reward | `GP:372-391` | **MISSING** compensation/guard (minor) |
| Locked booster tap | `level < unlock` | Locked look, `onLocked` toast explains unlock level; not usable | `booster_bar.dart:112-145`, `booster_button.dart:94-107`, `GP:679-682` | OK |

## C. Level start / navigation

| Action | Precondition | Result today | Check location | Status / finding |
|---|---|---|---|---|
| Home PLAY / Map Play at level 1–10 | Any hearts | Starts without heart | `H:135-137`, `level_start_gate.dart:15-39` | OK |
| Home PLAY / Map Play at level ≥11 | 0 hearts, no same-level saved game | Opens `NoHeartsDialog` | `level_start_gate.dart:23-38` | OK |
| Home PLAY / Map Play at level ≥11 | 1+ hearts or unlimited | Starts; no heart deducted on start (deducted on loss) | `level_start_gate.dart:20-31`, `H:135-139` | OK |
| Home PLAY / Map Play with saved game | Saved game same level, not over, 0 hearts | Resumes without heart | `level_start_gate.dart:25-29` | OK |
| Home PLAY / Map Play with saved game of another level, 0 hearts | Saved level != target | Saved game ignored; gate blocks | `level_start_gate.dart:25-27` | OK |
| Direct `/game/:level` | 0 hearts, level ≥ 11 | Loads board with no dialog (REPRODUCED: `directGame11AtZero loaded=true hearts=0 noHeartsDialog=false`) | `AR` game route builds `GamePage`; no gate in `GP.initState` | **MISSING** heart gate (blocker #10) |
| Direct `/game/10001` or level > currentLevel | Invalid/out-of-range level | Repository/generator clamps non-positive to 1; levels are generated for any positive number up to repository limits; map prevents > currentLevel; router has no numeric/cap guard | `level_generator.dart` (`number < 1 ? 1`), `AR`, map `map_node_state`/controller | **MISSING** direct-route cap (major) — verify repository for >10000 (test needed) |
| Open map locked node | `level > currentLevel` (unlock rule) | Shake + toast, no navigation | `level_map_page.dart` node tap, `map_node_state.dart` | OK |
| Level Complete Continue | Next level 1–10 | Starts next without heart check? `_continue` checks `canStartLevel` only for next (returns true for 1–10) | `LCP:119-138` | OK |
| Level Complete Continue | Next level ≥11, 0 hearts | Opens NoHeartsDialog before interstitial | `LCP:120-131` | OK |
| Level Complete Continue double tap | `_leaving` guard | Second call ignored after first sets `_leaving = true` (set only in `_leave`, `_continue` awaits heart dialog before `_leave`) | `LCP:139-176`, `GP` | **partial**: two taps before `_leave` sets flag could both call `_leave`? First sets immediately at start of `_leave`; double Continue at 0 hearts can open two NoHeartsDialogs (`_leaving` reset false after dialog) | **MISSING** in-flight flag for `_continue` (major) |
| Level Complete back during finish animation | `PopScope` `_home` → `_leave` | Uses `_leaving` guard; one navigation; interstitial decision runs | `LCP:249-254,139-176` | OK (needs animation-specific test) |

## D. Leaving, saving, hearts

| Action | Precondition | Result today | Check location | Status / finding |
|---|---|---|---|---|
| Open level 11, leave with 0 moves, back + Leave | No "started" action | No heart lost; no save (REPRODUCED) | `GP:339-349`; no `loseHeart` call on leave | OK for rule (c) |
| Open level 11, 1 move, leave back + Leave | Started | **No heart lost**, saved game stays (REPRODUCED: `oneMoveThenLeave hearts=1 saved=true`) | `GP:339-349` | **MISSING** heart charge on leave (major #10) |
| Leave via Home from game | Started | No heart lost; saved game kept | `GP:510` (LoseDialog home) / `AN.backOrHome` | **MISSING** charge (same) |
| Restart during started level | Moves made / none | No heart lost; `controller.restart` deletes saved and starts fresh | `GP:286-293`, `GC` restart | **MISSING** charge/decision (#10) |
| App pause/background | Playing | `_cancelDrag`, profile `flush()`; save queue not explicitly flushed? Controller debounce; lifecycle flush covers profile | `GP:149-155` | OK partial (in-progress save flush needs check) |
| App kill / process death | Playing | Latest debounced in-progress save survives; no heart lost | `in_progress_store.dart`, `GC` `_persist` debounce | **INFO/decision** (#10) |
| Fail level ≥11 (moves 0) | Heart > 0, not unlimited | One heart lost, saved game deleted, profile flushed | `GP:479-492`, `HC:46-50`, `H:81-93` | OK rule (a) |
| Fail level with unlimited hearts | Unlimited active | `loseHeart` no-op; dialog Retry/NoHearts not blocked | `H:83`, `H:135-139` | OK |
| Fail at 0 hearts (possible via direct route) | count 0 | `loseHeart` returns false (no negative) | `H:84` | OK no negative; direct route is gap |
| Lose dialog countdown | Next heart timer | Hard-coded `'12:34'` shown, not real timer | `lose_dialog.dart:150` | **WRONG** (extra finding) |
| Level Complete Continue/Home at 0 hearts | `NoHeartsDialog` | Live dialog with watch ad/refill/unlimited; Continue blocked until heart/unlimited | `LCP:120-131`, `no_hearts_dialog.dart:211-270` | OK |
| Heart chip tap on Home/Map/Game | Any | Nothing (no tap handler) | `heart_indicator.dart` (no GestureDetector); `home_page.dart:126-133`; HUD `_HeartsChip` | **MISSING** rule (e) (major #10) |
| Refill 90 coins button double tap | `_busy` not checked in `_refill` | `refillHeartsWithCoins` called each tap; second fails insufficient coins after first | `no_hearts_dialog.dart:175-190` | **partial** no busy guard (minor) |
| Watch-ad heart double tap | `_busy` set synchronously | Only one ad; `_busy` reset after | `no_hearts_dialog.dart:157-173` | OK |

## E. Ad flows

| Action | Precondition | Result today | Check location | Status / finding |
|---|---|---|---|---|
| Rewarded ad | Consent denied/ads not allowed | `showRewarded` returns false → toast `toastAdNotAvailable`, no grant | `rewarded_ad_service.dart` impl, `GP:375-389`, dialogs | OK (verify fake path) |
| Rewarded ad | Ad failed / user closed | Returns false; toast; no reward | same | OK |
| Rewarded ad | Rewarded completed twice for same grant | Grant id protects coin/heart/extra-moves/booster (`ad-heart-<millis>`, `extra-moves-<level>-<attemptId>`, `ad-boost-...`); hint has no grant id but applies one hint per completion call | `HC:54-82`, `booster_empty_dialog.dart:87-95`, `GP:519-540` | OK mostly; millis grant id can collide only same ms (minor) |
| Rewarded ad | Double tap ad button | `NoHeartsDialog._watchAd` has `_busy`; `LoseDialog._adBusy`; `BoosterEmptyBody._busy`; hint flow has **no** busy guard on dialog button/ad callback | `no_hearts_dialog.dart:157`, `lose_dialog.dart:98-110`, `booster_empty_dialog.dart:70`, `GP:372-391`, `hint_ad_dialog.dart:34-46` | **MISSING** hint double-tap guard (minor) |
| Rewarded ad | Screen changed/level left while ad plays | Mounted checks after await (`!mounted return`), but ad watched and no reward; game page hint checks `mounted` but not that same game session still active | `GP:375-386`, `no_hearts_dialog.dart:160-170`, `booster_empty_dialog.dart:76-97` | **MISSING** session token (major #15) |
| Rewarded ad | App paused during ad | Audio suspended; ad SDK handles; no app-level lifecycle guard | `app_audio_service.dart:265-282`; `rewarded_ad_service.dart` | CODE-ONLY; verify |
| Interstitial | Not loaded | `shouldShowInterstitial` requires `adReady`; if not ready, navigates and `preload()` | `interstitial_policy.dart:21`, `LCP:163-172` | OK |
| Interstitial | Ads removed/consent denied | `adsAllowed false` → no show | `interstitial_policy.dart:21` | OK |
| Interstitial | Double leave | `_leaving` guard | `LCP:145-147` | OK |

## F. Purchases and shop

| Action | Precondition | Result today | Check location | Status / finding |
|---|---|---|---|---|
| Buy product | Already owned (remove_ads, processed purchase id) | `PurchaseGrantService.alreadyProcessed` returns `alreadyProcessed`; owned entitlement hides/disable? Shop card shows `state.owned` for non-consumable | `PGS:27-34`, `shop_item_card.dart` states | OK (blocked purchase idempotent) |
| Buy product | Double tap | Shop controller `buying` state? Card button disabled/loading (`ProductCardState.buying`) | `shop_item_card.dart:40-50`, `shop_controller.dart` | OK (verify controller single-flight) |
| Buy product | Pending purchase | Returns pending state; shop shows pending; no reward granted | `PS` (`purchase_models.dart` pending), `purchases_pending.png` doc | OK (restore needed to settle) |
| Restore purchases | Multiple/unknown/old products | Service iterates owned purchases, maps via `productSpecById`, restores non-consumables/entitlements; count toast | `PS.restore`, `PGS`, `settings_page.dart:39-53` | OK; restore result toast |
| Remove Ads | After purchase | `adsRemoved` true; `bannerAdsEnabledProvider` false; interstitials/rewarded blocked via `adsAllowed` | `PGS` switch, `ads_gate.dart`, `banner_slot.dart` | OK |
| Unlimited hearts purchase | Existing unlimited active | `UnlimitedHeartsReward` extends from current `hearts.unlimitedUntilUtc` (per `PGS:90+`), stacking time; no negative | `PGS:88-120`, `heart_state.dart` | OK (verify extension rule in tests) |
| Buy coin pack | #5 removes products | `CoinsReward` grants via `applyGrant`; product IDs coins_500/1500/4000 | `product_catalog.dart:72-96`, `PGS:39-41` | Obsolete after #5; **MISSING** policy for existing unprocessed coin purchases (major conflict) |
| Buy with fake/offline | Store unavailable | Fake gateway grants; real store fails with toast, no grant | `fake_purchase_gateway.dart`, `PS` | OK |
| Reset progress during purchase/ad in flight | Flight pending | Reset calls `profileProvider.notifier.resetProgress()`; no lock; in-flight purchase/ad grant may land after reset or be lost | `SP:193-201`; no guard in `PGS`/`GP` | **MISSING** in-flight guard (major) |

## G. Economy, rewards, chest

| Action | Precondition | Result today | Check location | Status / finding |
|---|---|---|---|---|
| Add/spend coins or booster negative | Amount ≤0 / negative stock | `earnCoins` rejects ≤0? `spendCoins` checks balance; boosters `_nonNegative` parse, `consumeBooster` checks count >0; `addBooster` rejects amount ≤0? Verify | `Econ:60-160` | OK mostly (tests cover negative parse; verify addBooster amount ≤0) |
| Duplicate grant id | Same grant replayed | `applyGrant` checks `p.hasGrant(grantId)` → `AlreadyClaimed`; recentGrants capped 20 | `Econ:166-195` | OK |
| Win reward | First completion vs replay | First: coins + stars + currentLevel; replay: only bestStars + completedSinceInterstitial increment; grant `win-<level>` | `Econ:197-243` | OK; coins removed #5 |
| Open chest | Non-chest level / already opened / no pending | `isChestLevel` false → LimitReached; `hasGrant('chest-<level>')` → AlreadyClaimed; pending ≤0 → LimitReached | `Econ:245-285` | OK |
| Open chest | Pending > 0 | Consumes one, grants coins/boosters, increments chestsOpened | `Econ:262-283` | OK |
| Daily claim | Same local date twice | `DailyRewardRules.calendar` marks claimed; `claim()` returns null if not claimable; grant id `daily-<date>` idempotent | `DC:52-93`, `DR` | OK |
| Daily claim | Clock rollback/forward | Rules use local date key/streak; rollback to earlier date? Need test; grant id per date blocks same date only | `DR` | CODE-ONLY; add rollback tests (minor) |
| Reset progress | Reset | Clears coins/hearts/stars/boosters/daily etc., keeps settings; saved in-progress game? | `profile_controller.resetProgress`, `test/pages/persistence_test.dart` | OK per existing test; check in-progress file (extra) |

## H. Settings, language, map, lifecycle

| Action | Precondition | Result today | Check location | Status / finding |
|---|---|---|---|---|
| Toggle music/sfx/haptics | Settings | Persists settings; audio service `setSettings` live | `settings_controller.dart`, `app_audio_service.dart:244-263` | OK |
| Reset progress while ad/purchase in flight | Flight pending | No lock as above | `SP:193` | **MISSING** |
| Change language during dialog | Dialog open | Locale override rebuilds MaterialApp/root; dialogs rebuild with existing route? `localeOverrideProvider` watched in `main.dart:130`; modal routes keep context but localized strings read via `context.l10n` on rebuild | `main.dart:130`, `locale_override.dart` | CODE-ONLY; needs widget test (minor risk) |
| Language change during tutorial/tooltip | Tutorial active | Tutorial text rebuilds via context; hard-coded `'Got it'/'Next'` stay English | `tutorial_overlay.dart:121-122` | **MISSING** l10n (covered #7) |
| Tap locked map node | level > currentLevel | Shake + toast, no open | `level_map_page.dart` node handler | OK |
| Tap level beyond currentLevel via map start sheet | Locked list? | Map only offers unlocked/current nodes; level start sheet uses current level | `level_start_sheet.dart`, `map_controller.dart` | OK (verify sheet current) |
| App pause during drag | Drag active | `didChangeAppLifecycleState` not resumed → `_cancelDrag()` + profile flush | `GP:149-155` | OK |
| App pause during ad/purchase | Flight pending | No dedicated pause handling; ad SDK own UI; purchase stream owns result; on resume UI rebuilds from provider | `rewarded_ad_service.dart`, `PS` | CODE-ONLY; verify on device |
| Back/dialog route while ad or purchase pending | Flight pending | Dialog back can dismiss; ad result checks `mounted`; purchase grant still applies atomically by purchase id | `no_hearts_dialog.dart`, `PGS` | OK partial; purchase feedback after reset is risk |
| Memory/perf | Long run | No leak found in warm probe; `flutter test` pass; debug files `AUDIT` checks clean | baseline `flutter analyze` 0 issues, `flutter test` 1297 pass | INFO |

## Finding summary (from matrix)

| Severity | Finding | Issue |
|---|---|---|
| blocker | Direct `/game/:level` bypasses heart gate at 0 hearts | #10 |
| major | Leaving a started level does not cost a heart | #10 |
| major | Heart chip tap does nothing (Home/Map/Game) | #10 |
| major | Zero-stock booster opens dialog, no green ad chip; no single-flight/session guards in `_useBooster` | #15 |
| major | Direct route has no level > currentLevel/10001 cap; verify repository clamp | #14/#17 |
| major | Level Complete Continue double-tap guard only in `_leave`; two NoHeartsDialogs possible | #17 |
| major | Reset progress can race in-flight purchase/ad | #17 |
| major | Obsolete coin pack purchases have no handling after #5 | #5/#17 |
| minor | Booster validity not pre-checked before ad; hint double-tap no busy guard; `LoseDialog` hard-coded countdown; tutorial hard-coded `'Got it'/'Next'` | #15/#7 |
| minor | Daily clock rollback behavior unverified | #11/#17 |
