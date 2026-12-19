# Hearts and economy rules

All numbers live in `lib/core/config/game_economy_config.dart`.

## Hearts

| Rule | Value |
|------|-------|
| Max hearts | 5 |
| Refill interval | 30 minutes for 1 heart (also while the app is closed) |
| First heart timer | set to `now + 30 min` when the first heart is lost |
| Hearts lost on loss | 1 on a LOST level (moves run out), deducted before the lose dialog |
| Hearts lost on leave | 1 on level 11+ when leaving a STARTED attempt (Home button, system back, restart). One attempt charges at most once. |
| Free leave | opening a level and going back without an accepted action; levels 1 to 10; unlimited hearts; app kill / process death (the saved game resumes and keeps its counters). Resuming never charges. |
| Attempt started | first engine-accepted player action (place, move, replace, remove, undo, hint, clear decoys, reveal). Stored in `game_in_progress.json` as `actionsAccepted`. |
| Charged leave | profile heart deduction and grant id `leave-<level>-<attemptId>` are flushed before the saved game is deleted. A failed profile save keeps the saved game. |
| Levels 1 to 10 | unlimited moves, never cost a heart (start, leave or loss) |
| Level 11 and up | need at least 1 heart (or a saved game for that level) to start; unlimited hearts always start |
| Direct route | every entry to `/game/:level` goes through the one start gate; a locked level or a level with 0 hearts cannot start |
| Heart chip | tapping the chip on Home, the game HUD or the map header opens the hearts sheet |
| Refill with coins | 90 coins for a full refill (existing economy code kept; the hearts sheet shows no coin option) |
| Refill with ad | +1 heart, rewarded ad placement `heartRefill`, one ad = one heart, credit only on true, grant id `ad-heart-<timestampMillis>`. An ad heart does not move or reset the refill timer; at 5 hearts the timer is cleared. |
| Hearts sheet | reasons: `chip` (title "Hearts"), `noHearts` / `lost` (title "No hearts left"). Shows 5 heart icons, live "Next heart in mm:ss", "Watch ad +1 heart" (primary, green ad icon), small "Unlimited hearts" (opens the Shop Special tab). Full hearts: "Hearts are full", no ad button. Unlimited: infinity and end time, no ad button. Ad unavailable: existing toast. No coin option. |
| Lose dialog | shows the live countdown (not a fixed time). Retry needs a heart on level 11+; at 0 hearts Retry becomes "Watch ad for a heart" (green ad icon); after the ad gives the heart, Retry runs at once through the start gate. |
| Unlimited hearts | `unlimitedUntilUtc` in the future: no heart is lost, infinity shown; no UI or purchase yet |

`HeartRules.sync(state, nowUtc)` is the single place for refill logic. It runs
on app start, on resume, every countdown tick, and before any hearts read or
write.

- `elapsed = now - nextRefillAtUtc`: hearts due = `1 + elapsed ~/ 30 min`.
- Next due time moves by whole intervals (the remainder carries).
- At 5 hearts the timer is cleared.
- Losing a heart at 0 does nothing.

Anti-cheat (clock rollback): `lastSeenUtc` is stored on every sync. If
`now < lastSeenUtc`: no hearts are granted, `nextRefillAtUtc` does not move
earlier, and `lastSeenUtc` stays at its old value until real time passes it
again.

Known limit: moving the clock FORWARD cannot be prevented offline. A player
who sets the phone clock ahead gets hearts early. Only server time can stop
that.

## Economy

| Item | Price / value |
|------|---------------|
| Starter coins | 100 |
| Starter boosters | undo 3, Clear Decoys 1, Reveal 1 |
| Hint inventory | retired (not stored) |
| Buy Undo | 50 coins |
| Buy Clear Decoys | 80 coins |
| Buy Reveal | 80 coins |
| Heart refill (full) | 90 coins |
| Win reward | 20 + 20 × stars (stars 1..3), only on first completion |
| Replay of a finished level | pays nothing |
| Chest | every 10 levels from level 20 (20, 30, 40, ...) |
| Chest number for level | `level ~/ 10 - 1` |
| Chest reward | coins 100 + 20 × number, 1 Undo, 1 Clear Decoys from chest 2, 1 Reveal from chest 3 |

Rules:

- Coins and boosters never go negative.
- Every method is atomic: compute the new profile, validate, commit once.
- Grants use a grant id stored in `recentGrants` (last 20): win reward
  `win-<level>`, chest `chest-<level>`, daily claim `daily-yyyy-MM-dd`.
  A repeated grant id pays nothing (`AlreadyClaimed`).
- Hint: first hint per level attempt is free; later hints need a rewarded ad.
  No inventory is consumed.
- Clear Decoys: the first use ever is free (`clearDecoysFreeUsed`), later uses
  consume inventory.
- A booster at 0 inventory opens BoosterEmptyDialog: "Watch ad · +1"
  (rewarded seam, placement `boosterRefill`, credit only on true) or
  "Buy · N coins" (price above; not enough coins shows a toast and keeps the
  dialog open).
- Completing a level: `highestCompleted` up, `bestStars` keeps the best,
  `currentLevel = max(currentLevel, level + 1)` (never decreases, 10001 after
  level 10000), `stats.levelsCompleted +1`, win reward once, one pending chest
  on chest levels.
- Opening a chest consumes one pending chest, credits the chest reward and
  increments `chestsOpened`. An unopened chest stays pending after a restart.
- Reset progress: profile and game in progress return to fresh defaults with
  hearts full; settings and language stay.

## Daily reward

| Day | Reward |
|-----|--------|
| 1 | 50 coins |
| 2 | 1 Undo |
| 3 | 100 coins |
| 4 | 1 Clear Decoys |
| 5 | 150 coins |
| 6 | 1 Reveal |
| 7 | 300 coins + 1 pending chest |

Rules:

- Claimable when the local calendar date is after `lastClaimLocalDate`, or
  when there was never a claim.
- Streak advances only when the previous claim was exactly yesterday; day 7
  goes back to day 1. A missed day restarts the streak at day 1.
- Clock moved back or an earlier local date: nothing is claimable and the
  streak does not reset.
- Grant id `daily-yyyy-MM-dd` makes the claim idempotent.
- Home shows the red dot only when claimable. The splash auto-open happens
  only when claimable.

## What is not protected

- Moving the device clock forward (offline).
- Editing the save file on a rooted device (plain JSON, no signature).
- No cloud save: a reinstall clears all progress.
- Time zone changes can move the local date; claiming uses the local calendar
  date and never pays twice for the same date string.

## Extra moves heart refund

When `+3 moves (ad)` succeeds after a loss on level 11 or higher, the heart
that this loss deducted is refunded once with the grant id
`extra-moves-<level>-<attemptId>`. The refund works even when hearts changed
or refilled in the meantime and never exceeds the maximum (a full heart bar
stays full; the grant is still recorded). If the ad fails, nothing changes:
the heart stays lost and the dialog stays open. The Lose dialog hides the
option once it was used in that level attempt.

The refund also sets the attempt's `heartCharged` flag back to `false`, so a
leave after the refund opens the attempt as chargeable again and a later leave
on level 11+ charges 1 heart. The leave charge uses the grant id
`leave-<level>-<attemptId>`, so one attempt never charges twice unless the
refund re-opened it.

## Leaving and restarting a started attempt

- Not started (no accepted action): no dialog, leave immediately, delete an
  empty saved game if any, no heart.
- Started, free (levels 1 to 10 or unlimited hearts): confirm dialog "progress
  will be lost" (leave) or "progress will be lost" (restart), no heart.
- Started, charged (level 11+, not unlimited, not already charged): confirm
  dialog "You will lose 1 heart." Confirm charges once (if hearts are already
  0 nothing is deducted but the attempt is marked charged), deletes the saved
game, then navigates or restarts. Cancel does nothing.
- Restart after confirm: charge if the rule applies, reset the attempt with a
  new `attemptId`, then run the start gate. If the gate returns `NeedsHeart`,
  go Home and open the hearts sheet (reason `noHearts`).
- Double taps and rapid back presses: the leave flow runs once (single
  flight). Back during the finish animation or while an ad is shown does
  nothing.
- Winning (Level Completed Home/Continue) and the lose dialog Home never
  charge a second time.
