# Fix 1 plan — back navigation, hearts, start/leave validations

Scope: audit issue 2 (back navigation), issue 10 (hearts), and the level
start/leave rows of issue 17. No coins, boosters, level data, tutorials,
banner, audio, home/settings/map design or existing translations change.

## Decisions taken (from the task rules)

1. A level attempt starts when the engine accepts the first player action
   (place, move, replace, remove, undo, hint, clear decoys, reveal). A rejected
   action does not count. Opening a level and leaving without an accepted action
   is free.
2. Levels 1 to 10 never cost a heart (start, leave, loss). Unlimited hearts
   never cost a heart.
3. On level 11 and above, leaving a STARTED attempt costs exactly 1 heart on
   Home button, system back and restart. Losing still costs 1 heart. One
   attempt can charge at most once.
4. A charged leave deletes the saved game in the same operation. App kill is
   free: the saved game resumes and keeps its counters. Resuming never charges.
5. The "+3 moves (ad)" refund sets `heartCharged = false`, so a later leave
   charges again. The refund's own grant id stays
   `extra-moves-<level>-<attemptId>`.
6. Max 5 hearts, 1 heart per 30 minutes (existing `HeartRules.sync`). Tapping a
   heart chip anywhere opens the hearts sheet. One rewarded ad gives 1 heart.
   An ad heart keeps the refill timer unchanged; at 5 hearts the timer is
   cleared.
7. Starting level 11+ with 0 hearts and no saved game for that level opens the
   hearts sheet instead of the game. In the lose dialog at 0 hearts, Retry
   becomes "Watch ad for a heart"; after the ad the game retries at once.
8. The attempt is stored inside `game_in_progress.json`; profile schema stays
   v4. Old saved games default `actionsAccepted` to 1 when a die is on the
   board, `movesUsed > 0`, or old history exists, else 0; `heartCharged` false.

## Flow

```
open /game/N (Home PLAY, Map Play, Continue, Retry, restart, direct route)
        |
        v
  StartGate.decide(level, currentLevel, hearts, now, hasSavedForLevel)
        |
        +--> AllLevelsDone  -> Home
        +--> NotUnlocked    -> toast "Complete level n first"; Home if no stack
        +--> NeedsHeart     -> hearts sheet (reason: noHearts)
        |                       | ad/unlimited -> Allowed -> open level
        +--> Allowed        -> GamePage loads board / resumes saved game
                                |
                                v
                    accepted engine action -> actionsAccepted += 1 (saved)
                                |
        leave request (Home, system back, restart, single flight)
                                |
                                v
        LeavePolicy.decide(level, attempt, heartState, now)
                                |
          +---------------------+----------------------+
          | not started         | started free            | started charged
          | no dialog           | dialog progress lost    | dialog lose 1 heart
          | delete empty save   | confirm: delete save    | confirm:
          +---------------------+-------------------------+  chargeForLeave()
                                                              (grant id
                                                              leave-L-attempt,
                                                              profile flushed
                                                              first)
                                                              then delete save
                                                              then navigate/restart
```

Restart after entry/confirm: `GameController.restart()` makes a fresh attempt
with a new `attemptId`, then the same `StartGate` runs. If the gate says
`NeedsHeart`, the app goes Home and opens the hearts sheet (reason `noHearts`).

Loss: `HeartsController.loseHeartForAttempt(level, attemptId)` deducts the
heart, records the attempt as charged with the same grant id
`leave-<level>-<attemptId>` in one profile commit and flushes; the game state
gets `heartCharged = true`; the saved game is deleted and flushed before the
dialog. Retry after a loss has no charge for the lost attempt (it is over); at
0 hearts Retry becomes "Watch ad for a heart", which grants a heart and retries
through the start gate.

## Files

### Create
- `lib/core/routing/back_policy.dart` — pure route/location -> `BackAction`.
- `lib/core/routing/back_scope.dart` — one `PopScope` wrapper per page.
- `lib/features/game/domain/level_attempt.dart` — pure attempt model.
- `lib/features/hearts/domain/leave_policy.dart` — pure leave decision.
- `lib/features/game/application/start_gate.dart` — sealed `StartDecision` and
  the single `decideStart` / `runStartGate` implementation.
- `lib/features/hearts/presentation/hearts_sheet.dart` — one hearts sheet and
  `showHeartsSheet`.
- `test/navigation/back_matrix_test.dart` — every route and overlay.
- New unit and widget tests (Step 6), integration tests
  `integration_test/fix1_*.dart`.
- `docs/fix1_verification.md`, `docs/reference/fix1_*.png`.

### Change
- `android/app/src/main/AndroidManifest.xml` — add
  `android:enableOnBackInvokedCallback="true"` on `<application>` so the
  installed Flutter engine receives Android 13+ predictive back events
  through the same PopScope path (`FlutterFragmentActivity.onBackPressed` and
  the `enableOnBackInvokedCallbackState` engine key read the manifest flag).
- `lib/core/routing/app_navigation.dart` — Settings, Shop, Map, Credits are
  pushed from Home; `backOrHome` stays pop-or-Home; add a push helper.
- Pages: `home_page.dart` (chip tap, push navigation),
  `settings_page.dart`, `shop_page.dart`, `credits_page.dart`,
  `level_map_page.dart` (BackScope, chip tap, start gate),
  `game_page.dart` (attempt counters, leave flow, start gate guard, chip tap,
  back policy, lost-state flow), `level_complete_page.dart` (BackScope, start
  gate on Continue, go-based replacement), `splash_page.dart` (back ignored).
- `lib/features/game/application/game_controller.dart` — attempt fields,
  accepted-action counter, save/restore, restart clears attempt.
- `lib/features/game/application/level_start_gate.dart` — thin wrapper over
  `start_gate.dart`.
- `lib/features/game/data/in_progress_store.dart` — save `actionsAccepted` and
  `heartCharged`; old-save defaults.
- `lib/features/hearts/application/hearts_controller.dart` — `chargeForLeave`,
  `loseHeartForAttempt`, ad-heart grant unchanged.
- `lib/shared_widgets/indicators/heart_indicator.dart` — optional `onTap`
  with a 48 dp touch target, Semantics button, same visual.
- `lib/features/game/presentation/widgets/game_hud.dart` — tappable hearts
  chip with `onHeartsTap`.
- `lib/features/game/presentation/dialogs/lose_dialog.dart` — live countdown,
  ad heart Retry at 0 hearts, single-flight ad.
- `lib/shared_widgets/dialogs/no_hearts_dialog.dart` — removed from every flow;
  file kept only because the dev gallery still displays the presentational
  widget.
- `lib/shared_widgets/dialogs/game_dialog.dart` and
  `lib/shared_widgets/panels/game_bottom_sheet.dart` — back is consumed by the
  top overlay and blocked when non-dismissible / while an ad or purchase is in
  flight.
- `lib/l10n/app_en.arb` (with `@description`) and the other shipped ARBs (same
  English fallback), `docs/translation_status.md`.
- `docs/hearts_and_economy_rules.md`, `docs/game_rules.md`,
  `docs/save_schema.md`, `task_plan.md`, `progress.md`.
- Existing tests whose expected flow changed (hearts sheet replaces
  NoHeartsDialog in flows; lose dialog live countdown/ad retry).

### Delete
- None (NoHeartsDialog stays for the dev gallery).

## Out of scope (untouched)
Coins and coin options, boosters and stock, level data, tutorials, banner
size, sounds/music, home/settings/map visual design, existing translation
values, `android/gradle.properties` (restored if changed for a build).
