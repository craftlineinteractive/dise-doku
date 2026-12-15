# Audio events

Every player-visible event, its sound and haptic, and where it is fired. Line
numbers are updated after wiring. The sound column names the `Sfx` / `Jingle`
role from `lib/core/audio/`. Haptics go through the existing `UiFeedback`
haptics implementation and respect the haptics setting.

| Event | Sound | Haptic | Triggered at |
|---|---|---|---|
| Die lifted (tap select, drag start, board die lifted) | `pickupDie` | selectionClick | `lib/features/game/application/game_controller.dart` `selectTray` / `tapCell` (board pick-up); `lib/features/game/presentation/pages/game_page.dart` `_startBoardDrag` |
| Die dropped (accepted place, move, replace) | `placeDie` | lightImpact | `lib/features/game/application/game_controller.dart` `_apply` |
| Die returned to tray | `pickupDie` | selectionClick | `lib/features/game/application/game_controller.dart` `_apply` (`Removed`) |
| Place rejected (occupied, locked, hole, hint die) | `invalid` | mediumImpact | `lib/features/game/application/game_controller.dart` `_reject` with placement flag / `_apply` (`Rejected`) |
| Clue matched (once per action) | `tileGreen` | lightImpact (skipped in the same action as `dieDropped`) | `lib/features/game/application/game_controller.dart` `_apply`, using `ClueMatchDetector.becameMatched` |
| Hint placed | `hint` | mediumImpact | `lib/features/game/application/game_controller.dart` `_apply` (`Hinted`) |
| Undo used | `undo` | selectionClick | `lib/features/game/application/game_controller.dart` `useUndo` |
| Clear Decoys used | `whoosh` | mediumImpact | `lib/features/game/application/game_controller.dart` `useClearDecoys` |
| Reveal used | `hint` | selectionClick | `lib/features/game/application/game_controller.dart` `_apply` (`Revealed`) |
| Level finished (start of finish hop) | `win` jingle, music ducked | existing finish-hop ticks (reduce motion: one heavyImpact) | `lib/features/game/presentation/pages/game_page.dart` `_handleWin` -> `GameEvents.levelFinished` |
| Level lost | `lose` jingle, then `heartLost` about 350 ms later | heavyImpact | `lib/features/game/presentation/pages/game_page.dart` `_handleLose` -> `GameEvents.levelLost` |
| Heart refilled (visible foreground tick only) | `heartRefill` | lightImpact | `lib/features/hearts/application/hearts_controller.dart` `sync(announceRefill: true)` called from `HeartTicker` timer |
| Reward claimed (daily claim, chest open) | `reward` jingle, plus `coin` when coins are included | success haptic | `lib/features/rewards/presentation/dialogs/daily_reward_dialog.dart` `_claim`; `lib/features/game/presentation/pages/level_complete_page.dart` `_openChest` |
| Coins earned (reward dialog count-up start) | `coin` | none | `daily_reward_dialog.dart` `_claim`; `level_complete_page.dart` `_openChest` |
| Restart / home confirmed | `whoosh` | none | `lib/features/game/presentation/pages/game_page.dart` `_confirmLeave` / `_confirmRestart` `onConfirm` |
| Game button tap | `tap` | lightImpact | `lib/core/feedback/audio_ui_feedback.dart` `tap` (called by buttons through `uiFeedbackProvider`) |
| Toggle switched on | `toggle` | selectionClick | `lib/shared_widgets/controls/game_switch.dart` -> `uiFeedbackProvider.toggle(on: ...)` -> `AudioUiFeedback.toggle` |
| Toggle switched off | silent | selectionClick | same as above |
| Dialog open | `dialogOpen` | none | `lib/core/feedback/audio_ui_feedback.dart` `dialogOpen` (called by `showGameDialog` / `showGameBottomSheet`) |
| Dialog close | `dialogClose` | none | `AudioUiFeedback.dialogClose` |
| Screen transition | none | none | router observer only changes music |
| Music per screen | `menu` / `gameA` / `gameB` | none | `lib/core/audio/music_director.dart` observer -> `AppAudioService.setScreenMusic` |
