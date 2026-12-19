# 11 — Daily reward: multi-reward days

## 1. What I reported (shortened)

Day 6 should give two rewards and Day 7 three rewards. Show the current `DailyRewardTable`, the reward spec model (can it hold several rewards per day?), the claim flow (`EconomyService` grant id per reward), the dialog layout for a multi-reward cell and the reward dialog showing several items. Because of issue 5 (coins removed) propose what days 1 to 7 could contain (suggestion table to approve) using boosters, hearts and the chest.

## 2. Current behavior

- **Table** (`lib/features/rewards/domain/daily_reward_table.dart:4-32`):
  - `enum DailyRewardKind { coins, undo, clearDecoys, reveal, chest }`.
  - `class DailyRewardEntry` has one `kind`, `amount`, optional `bonusCoins`; `coins => kind == coins ? amount : bonusCoins` (lines 5–17). **Cannot hold two non-coin rewards or two boosters.**
  - `DailyRewardTable.days` (lines 22–32):
    1. coins 50
    2. undo 1
    3. coins 100
    4. clearDecoys 1
    5. coins 150
    6. reveal 1
    7. chest 1 + `bonusCoins: 300`
  - `DailyRewardDay` wraps one entry and state (claimed/today/locked); `amount` returns coins if any else amount (lines 35–55).
- **Rules** (`daily_reward_rules.dart`): local-date claim, `nextStreakDay`, 7-day cycle; `grantId(date)` = `daily-yyyy-MM-dd`; one claim per local day.
- **Controller** (`daily_reward_controller.dart:42-93`): `claim()` resolves today's entry, builds one boosters map from single kind, calls `economyService.applyGrant(grantId: date, coins: entry.coins, boosters: boosters, pendingChests: entry.isChest ? entry.amount : 0, also: update lastClaimLocalDate/lastClaimUtcMillis/streakDay)`. One atomic grant; idempotent by date. If entry had multiple kinds the current code would drop all but one.
- **Dialog** (`daily_reward_dialog.dart`): 7 cells via `RewardCell` (`reward_cell.dart`) each with one icon/amount; `_claim()` calls `claim()`, then `RewardDialog.show(title: rewardDayTitle(day), amount: _rewardText(entry), icon: _iconFor(kind), coinBurst: includesCoins, claimLabel: ...)`. `_rewardText` handles one kind (`+50`, `+1 Undo`, etc.; lines 66–80). `RewardDialog` (`shared_widgets/dialogs/reward_dialog.dart`) has one icon circle (88×88), one amount `Text` line, optional coin burst, one button; **no multi-item list layout**.
- **Profiles**: `lastClaimLocalDate`, `lastClaimUtcMillis`, `streakDay` in profile (`player_profile.dart`), saved in profile JSON; reset progress behavior covered in `test/pages/persistence_test.dart`.
- **Tests/goldens**: `test/rewards/*`, `test/pages/goldens/daily_reward.png` (`screens/daily_reward_golden.png`).

## 3. Root cause

`DailyRewardEntry` models a single `kind`/`amount` plus `bonusCoins` only (`daily_reward_table.dart:5-17`), and the claim controller builds boosters from that single kind (`daily_reward_controller.dart:64-74`). `RewardCell` and `RewardDialog` assume one icon and one amount string. Day 6 has only Reveal and day 7 has Chest + 300 coins, not two/three distinct reward items.

## 4. Evidence

- Level: **CODE-ONLY** (source read). No new runtime test for day 6/7 was run; existing daily tests are in baseline 1297 pass.
- Screenshots: `screens/daily_reward_golden.png` (existing golden), `docs/reference/save_home_daily_claimed.png`.
- No timestamps or audio needed.

## 5. What the fix would need

- Replace single-kind entry with a list of reward items, e.g. `List<RewardItem>` where item is one of `undo`, `clearDecoys`, `reveal`, `hearts`, `chest`, `coins` (coins removed per #5) with amount; remove `bonusCoins` or make it an item. Day table then naturally supports 2/3 items.
- Claim: aggregate all items into one `applyGrant`: sum boosters per kind, `heartGrant` (new `applyGrant` field or `addHeart`? must stay one atomic profile commit with grantId), `pendingChests`, `also` streak update. Keep one grant id per date.
- Daily cell UI: `RewardCell` must render multiple small icons/amounts in a day cell (e.g. stacked/2-column mini items) and keep legible at 360×640 and 1.5 text scale; day 7 with three items needs a compact layout.
- Claimed dialog: `RewardDialog` needs a multi-item variant showing a row/list of icons and labels (e.g. `+1 Undo`, `+1 Clear Decoys`, `+1 Chest`) instead of one amount string; keep single-item variant for chest/other callers if needed; update semantics and `coinsEarned` events (remove coin burst if no coins).
- Add `heart` reward to `applyGrant` atomically (no double-grant, respect max 5 hearts, timer rules from #10); profile schema may need no new field because `recentGrants` already records date and `hearts` is existing.
- Update `DailyRewardRules` if needed, docs `hearts_and_economy_rules.md`, l10n strings (`rewardDayTitle`, cell semantics, new keys for multi items), tests and goldens.

### Suggested non-coin table (for approval)

| Day | Items (suggestion) | Notes |
|---|---|---|
| 1 | 2 Undo | Easy start, no coins |
| 2 | 1 Clear Decoys | Introduces booster |
| 3 | +1 Heart (ad-free refill) or 3 Undo | Heart reward needs atomic grant |
| 4 | 2 Reveal | Or 1 Reveal + 1 Clear Decoys |
| 5 | 1 Undo + 1 Clear Decoys (2 items) | Build toward day 6 |
| 6 | 2 items: 2 Reveal + 1 Clear Decoys | Requested minimum two |
| 7 | 3 items: 1 Chest + 1 Reveal + 1 Undo (or +1 heart) | Requested three |

Alternate if you want fewer boosters (because purchases sell packs): use hearts (1 heart on days 3/6/7) and chests instead. Decide before building.

## 6. Rules and validations

- Days 6 and 7 grant exactly the configured 2 and 3 items in one claim; every item is credited once; day 1–5 table has no missing items.
- Claim twice same local date does not grant twice (grant id `daily-yyyy-MM-dd`); clock rollback/forward behavior unchanged; streak updates once; pending chest count increments correctly; hearts respect max 5/unlimited rules.
- Daily cells and claimed dialog show every item without overflow at 360×640, 390×844, 430×932, 1.5 text scale; accessibility label lists all items.
- No coins appear if #5 removes them; existing saved profiles with old claimed date/streak still load.

## 7. Tests to add

- Table test: each day has expected item list; day 6 length 2, day 7 length 3; no coin kind after #5.
- Claim test for day 7 with fake profile: all items granted once, grant id recorded, second claim returns null/no change; day with heart respects cap; chest pending increments.
- Widget/golden tests for multi-item `RewardCell` and claimed `RewardDialog` at small/large sizes and text scales.
- Profile save/load after claim; reset progress retains settings/daily state behavior.

## 8. Risks and side effects

- Changing `DailyRewardEntry` touches `daily_reward_table.dart`, `daily_reward_controller.dart`, `daily_reward_dialog.dart`, `reward_cell.dart`, `reward_dialog.dart`, tests/goldens, docs.
- `RewardDialog` is shared by chest and other callers; adding a required parameter would ripple; keep existing single-item constructor default.
- New heart grants need careful interaction with heart timer (issue 10) and unlimited hearts (don't add beyond max).
- Changing daily rewards affects existing streak-save tests; keep `streakDay` semantics.

## 9. Open questions

- Approve or edit the suggested day 1–7 table above; should day 3/7 use hearts or boosters? Recommendation: table above with hearts replacing one booster if packs are sold.
- Should day 7 include a heart too, making it Chest + 2 boosters + heart (4 items) or strictly 3 items? Recommendation: strictly 3 for clarity.
- Should a heart reward show "+1 heart" or "full refill"? Recommendation: +1 heart.
