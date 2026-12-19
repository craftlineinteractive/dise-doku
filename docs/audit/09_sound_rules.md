# 09 — Sound rules

## 1. What I reported (shortened)

I want ONE button click sound only (no per-situation variations for buttons) and only TWO background music tracks: track 1 for Home and every non-game page, track 2 only while a level is played. List every place that plays tap, toggle, dialogOpen, dialogClose, whoosh or any UI sound; which events could stay (dice sounds, win, lose?) as a question. Describe the music director today (menu / gameA / gameB), what has to change for two tracks, which music files exist, and how cross-fade works between pages. Propose the final event table as a decision.

## 2. Current behavior

### UI feedback sounds (`lib/core/feedback/audio_ui_feedback.dart`)

| UiFeedback hook | Sound today | Where it is used (examples) |
|---|---|---|
| `tap()` | `Sfx.tap` | `GameButton._handleTap` (`game_button.dart:102`), `BoosterButton._handleTap` (`booster_button.dart:102`), HomeRoundAction, icon buttons |
| `success()` | `Sfx.rewardClaim` | reward claims, some confirmations |
| `error()` | `Sfx.invalid` | invalid actions |
| `pop()` | `Sfx.tap` (same file) | back/pop actions |
| `toggle({on})` | `Sfx.toggle` only when turning on; off is silent (lines 40–44) | Settings switches and other toggles |
| `dialogOpen()` | `Sfx.dialogOpen` | dialogs opened via `showGameDialog`/dialog helpers |
| `dialogClose()` | `Sfx.dialogClose` | dialog close |
| `selectionClick()` | no sound, haptic only | selection |
| impact hooks | no sound, haptic only | light/medium/heavy |

`GameButton.watchAd`/all buttons use the same `tap`. There is no per-button variation in `GameButton`, but there are extra UI sounds (`toggle`, `dialogOpen`, `dialogClose`, `rewardClaim`, `whoosh`) beyond a single click.

### Game events (`lib/core/feedback/app_game_events.dart`)

| Event | SFX / jingle | Haptic |
|---|---|---|
| `dieLifted`, `dieReturnedToTray` | `pickupDie` | selection |
| `dieDropped` | `placeDie` | light |
| `placeRejected` | `invalid` | medium |
| `clueMatched` | `tileGreen` | light (unless just dropped) |
| `hintPlaced` | `hint` | medium |
| `undoUsed` | `undo` | selection |
| `clearDecoysUsed` | `whoosh` | medium |
| `revealUsed` | `hint` | selection |
| `levelFinished` | jingle `win` | light ticks / heavy |
| `levelLost` | jingle `lose` + delayed `heartLost` (350 ms, `AudioConfig.heartLostDelay`) | heavy |
| `heartRefilled` | `heartRefill` | light |
| `rewardClaimed({includesCoins})` | jingle `reward`, optional `coin` | success |
| `coinsEarned` | `coin` | none |
| `restartOrHomeConfirm` | `whoosh` | none |
| map `unlockCelebration` | calls `rewardClaimed(includesCoins:false)` (jingle `reward`) | success |
| map lucky spot | `coinsEarned` (`coin`) + light haptic | light |

Other UI sounds: `whoosh` on restart/home confirm and clear decoys; `toggle`, `dialogOpen`, `dialogClose` only from UiFeedback. `Sfx` enum also has `diceRoll` (no use found), `win`/`lose`/`coin`/etc.

### Music today

- Tracks: `MusicTrack { menu, gameA, gameB }` (`lib/core/audio/music_track.dart:4-13`): `assets/audio/music/menu_loop.mp3`, `game_loop.mp3`, `game_loop_alt.mp3` (`app_assets.dart:121-125`).
- Mapping: `trackForLocation(location, level)` (`lib/core/audio/music_director.dart:8-42`):
  - `/game` or `/game/:level`: parses the level; **even → gameB, odd → gameA** (lines 20–24). So levels alternate music by parity.
  - `/splash`, `/home`, `/levels`, `/shop`, `/settings`, `/credits`, `/level-complete` → `menu` (lines 26–41).
  - `/dev` and unknown → `null` (no change).
- `MusicNavigatorObserver` (`music_director.dart:66-121`) listens to navigator push/pop/replace/remove and calls `audio.setScreenMusic(track)` for the new top route. One observer is added in `main.dart`.
- `AppAudioService.setScreenMusic` (`app_audio_service.dart:238-241`) stores track and calls `_music?.setTrack(track)` if music allowed (enabled, initialized, foreground, not degraded/suspended).
- `MusicController` (`lib/core/audio/music_controller.dart`): two player instances for cross-fade; `setTrack` sets source/volume on incoming, fades over `AudioConfig.crossfade = 600 ms` (line 12), stops old player after fade; supports duck to 0.12 over 250 ms, unduck, pause with `musicStopFade = 400 ms`, resume. On dispose of app/background `_stopSfxAndJingles`; audio focus not requested (`musicRequestsAudioFocus=false`, `sfxRequestsAudioFocus=false`).
- Music loop assets are `.mp3`; neither `game_loop.mp3` nor `game_loop_alt.mp3` is distinguishable by code other than file name. All three files exist in assets (`AppAssets.music.all`).

## 3. Root cause

`music_director.dart:20-24` picks `gameA` for odd levels and `gameB` for even levels, while non-game pages use `menu`. The request wants exactly two tracks: one non-game track and one game track regardless of parity. For UI sounds, `AudioUiFeedback` maps seven hooks to five different SFX (`tap`, `rewardClaim`, `invalid`, `toggle`, `dialogOpen`, `dialogClose`), and dialogs/toggles call them; a single click sound requires collapsing all button/sheet hooks to one SFX or a subset and keeping game-event SFX separate.

## 4. Evidence

- Level: **CODE-ONLY** (no listening possible). Event table from source above; `screens/audio_sound_lab_choices_reference.png`.
- Files: `audio_ui_feedback.dart:16-56`, `app_game_events.dart:57-180`, `music_director.dart:8-42`, `music_track.dart`, `audio_config.dart`, `music_controller.dart`, `app_assets.dart:22-39, 68-123`.
- I did not use the Sound Lab debug page or capture audio output.

## 5. What the fix would need

- Decision: keep only `Sfx.tap` for every button/UI tap; map `UiFeedback.success/error/pop/toggle/dialogOpen/dialogClose` to one click (or silence for dialogs), removing `rewardClaim`, `toggle`, `dialogOpen`, `dialogClose` from UI feedback. Keep haptics unchanged unless separately decided.
- Decide which game-event sounds stay: dice pickup/place (recommended), invalid (recommended), tileGreen (recommended), hint/undo/clear/reveal (recommended), jingles win/lose/reward (recommended), coin/heartLost/heartRefill/whoosh (decision; coin/heart likely go away with coins/settings changes). If a sound is removed, delete the `Sfx` enum entry, asset, gain, pool preload, alternate paths and `AudioConfig` mapping to avoid loading unused players.
- Two-track music: reduce `MusicTrack` to two entries (e.g. `app` = existing `menu_loop.mp3`, `game` = one of `game_loop.mp3`/`game_loop_alt.mp3`); remove the parity branch in `trackForLocation` and return the game track for all `/game/*`; delete the unused MP3 asset and `AppAssets.music` entry; update `audio_config.dart` gains map and tests.
- Keep `MusicNavigatorObserver` and 600 ms cross-fade; verify level-complete uses the non-game track (it already maps to `menu`).
- Update docs `docs/audio_events.md` / `docs/audio_plan.md`, Sound Lab choices and tests/goldens referencing gameA/gameB.

## 6. Rules and validations

- Every button tap plays the same click sound exactly once (or the decided single UI sound); no toggle/dialog-open/dialog-close variations on UI controls.
- Game events and jingles follow the approved table; win/lose play once per level result.
- Non-game screens (Home, Map, Shop, Settings, Level Complete, Splash) play track 1; `/game/:level` plays track 2 only; parity no longer changes track.
- Music off/sfx off, background/resume, app decline, degraded audio keep working; no unused tracks/SFX are preloaded.
- No music change on `/dev` routes (existing behavior) or document change.

## 7. Tests to add

- Unit tests for `trackForLocation`: all `/game/*` → game track, all non-game routes → app track, dev → null.
- Widget tests with fake `UiFeedback`/audio: every button type triggers one `tap`; no `dialogOpen/dialogClose/toggle` audio calls remain (if removed).
- `AudioUiFeedback` test for the final mapping; `Sfx` enum/asset test that only used files remain.
- Update `test/audio/*`, `test/ui/*` and sound lab tests/goldens.

## 8. Risks and side effects

- Removing dialog/toggle sounds can make an existing test expecting them fail; update tests intentionally.
- Deleting `Sfx` enum values touches `sfxGain`, `sfxChoices`, `AppAssets.sfxAlternates`, `SfxPool` preload count, Sound Lab and docs; missing a switch branch is a compile error (safe).
- Removing the third music track changes audio identity; confirm the two files are the desired ones and loop cleanly.
- Changing `MusicTrack` enum breaks saved? No, not persisted; only tests/docs.

## 9. Open questions

- Final event table: which game-event SFX stay, and should `coin`, `heartLost`, `heartRefill`, `whoosh`, `rewardClaim` remain? Recommendation: keep dice/invalid/tileGreen/hint/undo/clear/reveal + win/lose/reward jingles; drop coin/heartRefill/heartLost with coin removal or replace heart sounds per #10 decision; use `tap` for buttons and silence for dialog open/close.
- Which existing file should be the single game track: `game_loop.mp3` or `game_loop_alt.mp3`? Recommendation: `game_loop.mp3`, delete the alternate.
- Should dialog open/close have no sound at all, or the same click? Recommendation: no sound.
