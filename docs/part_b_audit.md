# Part B audit

Checked against the code on 2026-12-14, before any change in this task.
Status: DONE, PARTIAL or MISSING.

| # | Item | Status | Proof | What is missing |
|---|------|--------|-------|-----------------|
| 1 | Tray: replace-on-drop, faded ghost slot that stays in place | DONE | `game_page.dart` `_endDrag` calls `controller.placeAt` / `moveTo`; `game_controller.dart` `placeAt` uses `engine.replaceFromTray`. `game_state_mapper.dart` `_tray` keeps a slot with no dice (`count` 0). `tray_visual.dart` `isUsedUp` maps the slot to `DieKind.ghost`, so the faded die stays in its place. | Nothing |
| 2 | Hint die with bulb badge, free first hint, ad for more hints (seam, fake in debug, "ad not available" in release) | PARTIAL | Free first hint: `game_controller.dart` `useHint` and `canUseFreeHint`. Ad seam: `hint_ad_dialog.dart`, and the hint is applied when the ad is accepted. `die_visual.dart:16` says "with a bulb badge". | The bulb badge is not drawn: `dice_widget.dart` draws a corner badge only for `DieKind.locked` and `DieKind.decoy`. The release path says no "ad not available" message. |
| 3 | Clear Decoys: locked until 12, forced tutorial on 12, first use free | PARTIAL | Lock: `booster_unlock_config.dart` `clearDecoys: 12`. First free use: `game_page.dart` `_useBooster` (`freeClear`) and `game_controller.dart` `useClearDecoys`. | No forced tutorial on level 12. No seen flag in the mock player state. |
| 4 | NewFeatureChip: yellow NEW capsule and feature name for the unlock level and the next 2 levels | MISSING | `section_features.dart` holds the feature data (levels 11, 11, 11, 12, 16), but no chip widget exists. | The whole chip widget, its placement under the hearts row, the button NEW capsule, and the tests. |
| 5 | Level finish: every die hops with haptics (real service, setting respected, reduce motion handled), then the finish screen | PARTIAL | Hop: `dice_animations.dart` `DiceFinishPop`, `game_page.dart` `_finishing` 620 ms delay. Reduce motion: the hop is skipped. | No haptics at all: `ui_feedback.dart` is a no-op and has no impact methods. No success haptic, no reduce-motion success haptic. |
| 6 | Level Completed screen (a full screen, not a dialog) | MISSING | `win_dialog.dart` is a dialog opened from `game_page.dart` `_handleWin`. | A full screen route, its content, Continue, Home, and the removal of the dialog. |
| 7 | Chest feature: chest every 10 levels from 11, progress bar, reward table | MISSING | `chest_art.dart` draws a chest only for the day-7 daily reward. | The chest card, the progress bar, the reward table, the open animation and the claim. |
| 8 | One persistent banner host above the navigator | MISSING | `game_scaffold.dart` places `const BannerSlot()` inside every page; `main.dart` has no host. | A single host in the `MaterialApp.router` builder, its identity across routes, and the removal of the per-page slot. |
| 9 | Daily reward table (day 1 to 7 as listed) | PARTIAL | `daily_reward_mock.dart` `DailyRewardState.mock` has 20, 30, 40, 60, 80, 100 and day 7 250 plus a chest. Only coins are granted. | Fixed table with the listed amounts and the booster rewards: day 2 Undo, day 4 Clear Decoys, day 6 Reveal, day 7 300 coins and 1 chest. |
| 10 | End of game: level 10000 shows "All levels completed" with no Continue | MISSING | `level_repository.dart` defines `totalLevels` and `LevelsExhausted`, but no screen uses them. | The end state on the completed screen. |

## Result

MISSING: 4, 6, 7, 8, 10.
PARTIAL: 2, 3, 5, 9.
DONE: 1.

The steps below this file fix only these rows.

## Final status (after the fixes)

| # | Item | Final status | Proof |
|---|------|--------------|-------|
| 1 | Tray replace and ghost slot | DONE | unchanged from the audit |
| 2 | Hint die bulb, free hint, ad seam | DONE | `dice_widget.dart` hint badge + `HintBadgePainter`; `game_page.dart` free hint, `hint_ad_dialog.dart`, release shows "Ad is not connected in this build" |
| 3 | Clear Decoys lock, tutorial, free use | DONE | `clear_decoys_tutorial.dart`, `game_page.dart` `_maybeStartClearTutorial`, `player_mock.dart` `clearDecoysTutorialSeen` |
| 4 | NewFeatureChip | DONE | `new_feature_chip.dart`, `section_features.dart` `newAt`/`isNewAt`, `game_page.dart` `_featureRow`, `booster_button.dart` NEW capsule |
| 5 | Finish hop and haptics | DONE | `game_page.dart` `_playFinishHaptics`, `haptic_ui_feedback.dart`, `main.dart` provider override |
| 6 | Level Completed screen | DONE | `level_complete_page.dart`, route `/level-complete/:level`; `win_dialog.dart` removed |
| 7 | Chest feature | DONE | `chest_rewards.dart`, `level_complete_page.dart` `_ChestCard`, tests in `chest_rewards_test.dart` and `level_complete_test.dart` |
| 8 | One persistent banner host | DONE | `banner_host.dart`, `main.dart` builder, `banner_host_test.dart` |
| 9 | Daily reward table | DONE | `daily_reward_mock.dart` `DailyRewardTable`, `daily_reward_dialog.dart` credit |
| 10 | End of game | DONE | `level_complete_page.dart` `_isLastLevel`, `allLevelsCompleted` |
