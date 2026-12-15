# Audio events

Every player-visible event, its sound and haptic, and where it is fired. Line
numbers below match the wired code. The sound column names the `Sfx` / `Jingle`
role from `lib/core/audio/`. Haptics go through `AudioUiFeedback`'s composed
haptics delegate (`HapticUiFeedback` in the app) and respect both settings.

| Event | Sound | Haptic | Triggered at |
|---|---|---|---|
| Die lifted (tap select, drag start, board die lifted) | `pickupDie` | selectionClick | `lib/features/game/application/game_controller.dart` `selectTray` (line 311) / `tapCell` (line 361); `lib/features/game/presentation/pages/game_page.dart` `_startBoardDrag` (line 160) and `_startTrayDrag` (line 176) |
| Die dropped (accepted place, move, replace) | `placeDie` | lightImpact | `lib/features/game/application/game_controller.dart` `_apply` (lines 645-649) |
| Die returned to tray | `pickupDie` | selectionClick | `lib/features/game/application/game_controller.dart` `_apply` (`Removed`, line 655) |
| Place rejected (occupied, locked, hole, hint die) | `invalid` | mediumImpact | `lib/features/game/application/game_controller.dart` `_reject` (line 667) / `_apply` (`Rejected`) |
| Clue matched (once per action) | `tileGreen` | lightImpact (skipped in the same action as `dieDropped`) | `lib/features/game/application/game_controller.dart` `_apply` (line 648), using `ClueMatchDetector.becameMatched` |
| Hint placed | `hint` | mediumImpact | `lib/features/game/application/game_controller.dart` `_apply` (`Hinted`, line 651) |
| Undo used | `undo` | selectionClick | `lib/features/game/application/game_controller.dart` `useUndo` (line 480) |
| Clear Decoys used | `whoosh` | mediumImpact | `lib/features/game/application/game_controller.dart` `useClearDecoys` (line 500) |
| Reveal used | `hint` | selectionClick | `lib/features/game/application/game_controller.dart` `_apply` (`Revealed`, line 653) |
| Level finished (start of finish hop) | `win` jingle, music ducked | existing finish-hop ticks (reduce motion: one heavyImpact) | `lib/features/game/presentation/pages/game_page.dart` `_handleWin` (line 424) -> `GameEvents.levelFinished` |
| Level lost | `lose` jingle, then `heartLost` about 350 ms later | heavyImpact | `lib/features/game/presentation/pages/game_page.dart` `_handleLose` (line 456) -> `GameEvents.levelLost` |
| Heart refilled (visible foreground tick only) | `heartRefill` | lightImpact | `lib/features/hearts/application/hearts_controller.dart` `sync(announceRefill: true)` (line 34), fired only by the `HeartTicker` timer |
| Reward claimed (daily claim, chest open) | `reward` jingle, plus `coin` when coins are included | success haptic | `daily_reward_dialog.dart` `_claim` (line 55); `level_complete_page.dart` `_openChest` (line 151) |
| Coins earned (reward dialog count-up start) | `coin` | none | same lines as Reward claimed (line 56 / line 152) |
| Restart / home confirmed | `whoosh` | none | `lib/features/game/presentation/pages/game_page.dart` `_confirmLeave` (line 321) / `_confirmRestart` (line 334) `onConfirm` |
| Game button tap | `tap` | lightImpact | `lib/core/feedback/audio_ui_feedback.dart` `tap` (called by buttons through `uiFeedbackProvider`) |
| Toggle switched on | `toggle` | selectionClick | `lib/shared_widgets/controls/game_switch.dart` -> `uiFeedbackProvider.toggle(on: ...)` -> `AudioUiFeedback.toggle` |
| Toggle switched off | silent | selectionClick | same as above |
| Dialog open | `dialogOpen` | none | `lib/core/feedback/audio_ui_feedback.dart` `dialogOpen` (called by `showGameDialog` / `showGameBottomSheet`) |
| Dialog close | `dialogClose` | none | `AudioUiFeedback.dialogClose` |
| Screen transition | none | none | router observer only changes music |
| Music per screen | `menu` / `gameA` / `gameB` | none | `lib/core/audio/music_director.dart` observer -> `AppAudioService.setScreenMusic` |
