# 08 — SFX delay

## 1. What I reported (shortened)

Measure SFX delay. Trace tap → first audio sample: GameButton onTap → UiFeedback → AudioService.playSfx → pool → player.play. Check PlayerMode (lowLatency/mediaPlayer), preset vs setSource per play, stop/resume/seek per play, pool size/round-robin, whether play is awaited in UI, rate-limit drops/delays, async gaps, WAV vs MP3, audio context, Android AudioTrack/MediaPlayer behavior in the installed audioplayers source. Add temporary microsecond timestamp logging at each stage, run real-audio integration test or driver on emulator, report tap-to-player.play-return time and what plugin documents about latency. Say clearly audible delay cannot be measured here and what a phone test looks for. Compare audioplayers with SoLoud/flutter_soloud/just_audio (maintenance, latency, size, effort) and recommend one without installing.

## 2. Current behavior (code trace)

1. `GameButton._handleTap` (`game_button.dart:100-104`) calls `ref.read(uiFeedbackProvider).tap()` then `onPressed`.
2. `AudioUiFeedback.tap` (`audio_ui_feedback.dart:16-19`) calls `audio.playSfx(Sfx.tap)` and haptics.
3. `AppAudioService.playSfx` (`app_audio_service.dart:175-189`) checks initialized/degraded/sfxEnabled/suspended/foreground/disposed, then calls `_pools[sfx]?.play()` (synchronous, returns void).
4. `SfxPool.play` (`sfx_pool.dart:31-50`): checks disposed/empty; **rate limit 40 ms** (`AudioConfig.rateLimit`, `audio_config.dart:15`; same for all roles line 77) drops the event if `now - last < 40ms`; round-robin picks next player; calls `unawaited(player.play(volume).catchError(...))` — **fire-and-forget, never awaited by UI**.
5. `AudioplayersSoundPlayer` (`audioplayers_sound_player.dart:32-106`):
   - Player created with `AudioPlayer`; sets `PlayerMode.lowLatency` on Android (line 49-53; lowLatency is Android-only, uses SoundPool; iOS uses AVPlayer; mediaPlayer otherwise).
   - `setSource` at preload: `await _modeReady; await _player.setSource(AssetSource(relative));` (lines 42-46).
   - `play`: `await _modeReady; await _player.setVolume(volume); await _player.resume();` (lines 92-99). **Two sequential platform channel round trips per play** (setVolume, resume). `setVolume` and `resume` are both awaited in `play`, even though the pool ignores the returned Future.
   - `stop`/`pause`/`seek` exist but pool only calls `stopAll()` on suspend/background/settings/sfx-off; not on every play.
6. **Preload** (`app_audio_service.dart:73-145`): creates players for every `Sfx` (18 roles × pool size: 4 for tap/placeDie, 2 for rest = 40 SFX players), each `setSource`, `setLoop(false)`, `setVolume(volume)`; music controller and jingle players too. Preload duration measured earlier in `progress.md` as **1439 ms** (not re-measured now). If preload is not finished, `playSfx` does nothing (`_initialized` false), so early taps are silent.
7. **Audio context**: `configureAudioContext(requestsAudioFocus: AudioConfig.requestsAudioFocus)` where both music/sfx flags are `false` (`audio_config.dart:36-42`), usage/sonification settings are plugin defaults.
8. **Assets**: chosen SFX are `.wav` under `assets/audio/sfx/` (`app_assets.dart:22-39`); alternates directory exists but `sfx_choices.dart` selects `main` for every role. Music is `.mp3` (`app_assets.dart:121-125`). On Android SoundPool, WAV short sounds are normally supported; MediaPlayer would incur more decode latency.
9. **Plugin internals** (installed `audioplayers_android-5.3.0`):
   - `WrappedPlayer.setVolume` → `player?.setVolumeAndBalance(value, balance)` only if `!released` (lines 45–53). For SoundPool this calls `SoundPoolPlayer.setVolume` → `streamId?.let { soundPool.setVolume(...) }` (`SoundPoolPlayer.kt:142-145`).
   - `WrappedPlayer.play()` (lines 211–224): `if (!playing && !released) { playing = true; if (player == null) initPlayer() else if (prepared) requestFocusAndStart() }`.
   - `SoundPoolPlayer.start()` (`SoundPoolPlayer.kt:173-185`): if `streamId != null` it calls **`soundPool.resume(streamId)`**; else if `soundId != null` it calls `soundPool.play(soundId, volume, volume, 0, loop, rate)` and stores new `streamId`.
   - `WrappedPlayer.onCompletion` (line 298) resets state, but SoundPoolPlayer has no completion callback / no reset of `playing` or `streamId` on natural end in its start/stop paths (there is no listener reported in the lowLatency player object). After first play, `streamId` stays non-null and `playing` stays true, so a second call only resumes an already-ended stream unless `stopAll()` was called. `stopAll()` runs on suspend/background/settings changes (`app_audio_service.dart:250-252, 270-275, 349-351`), not between normal taps.
   - Pool size 2 for most roles, 4 for tap/placeDie: with the above, each lowLatency player may sound only once between `stopAll()` calls. **This is a strong CODE-ONLY suspicion of missing/repeated SFX on Android; it is not device-verified.**
10. **Jingle path**: `playJingle` uses the same player, awaits `player.play(volume)` then waits for completion stream with timeout (`app_audio_service.dart:192-235`).

## 3. Root cause (code-level)

- Two awaited platform-channel calls (`setVolume` then `resume`) on every SFX play (`audioplayers_sound_player.dart:96-98`), with the second starting only after the first returns. On top of that, the `play` future is fire-and-forget from `SfxPool` (`sfx_pool.dart:42-46`), so the UI never waits, but total start time accumulates the channel round trips and the Dart microtask gaps.
- Low-latency SoundPool path has no completion-driven state reset in the plugin; `setVolume` before `streamId` exists is also a no-op for the first play (`SoundPoolPlayer.kt:142-145`), and the first play already passes volume via `soundPool.play(...)` (line 179-183). Waiting for a no-op `setVolume` before `resume` adds a round trip with no audio effect.
- 40 ms rate limit silently drops repeated taps/placements (`sfx_pool.dart:37`), which can be perceived as missing sounds.
- Preload creates 40 players serially with `await` for source/loop/volume (`app_audio_service.dart:82-99`); earlier measured preload 1439 ms means early app sounds may be silent until it finishes.

## 4. Evidence

- Level: **CODE-ONLY** for latency path; **UNKNOWN** for actual tap-to-first-sample time.
- Intended measurement: temporary microsecond logging in `GameButton`, `AudioUiFeedback`, `AppAudioService.playSfx`, `SfxPool.play`, `AudioplayersSoundPlayer.play`, and real-audio integration test. The emulator integration build failed: Gradle `Could not close incremental caches` for `audioplayers_android` (and `in_app_purchase_android`, `webview_flutter_android`), log `screens/audit_banner_it.log`. I did not rerun `integration_test/audio_flow_test.dart`. **No timestamps were captured in this audit.**
- `progress.md` earlier measurement: preload 1439 ms (not reproduced now).
- I cannot hear audio; the audible delay itself was not measured. A phone test should use high-speed camera/audio loop or logcat timestamps around tap and first `AudioTrack` write, and check if each tap sounds (especially rapid taps and the second placement of the same face).
- Screenshot: `screens/audio_sound_lab_choices_reference.png` (existing sound lab reference).

## 5. What the fix would need

- Remove the awaited `setVolume` from the hot play path (set volume at preload / before first play, or pass volume directly to `resume`/`play` if supported); call `resume()` first; avoid `await`ing platform calls sequentially in `play` or at least only await one call.
- Lower/remove the per-role 40 ms drop window for tap/place, or replace with overlap prevention; make rate limiting explicit per role.
- Fix lowLatency reuse: use `PlayerMode.mediaPlayer` for SFX, or recreate/stop the player after each sound, or periodically `stopAll`, or switch to an audio plugin that supports reliable overlapping short sounds (see table).
- Parallelize preload (Future.wait over roles) or preload only core UI sounds first (tap) then the rest; report preload duration in debug log.
- Ensure `_modeReady` settles before first use and the first tap after preload is not silent; handle app lifecycle stop/resume.
- If using WAV, keep short PCM WAVs; check size and SoundPool compatibility.

### Plugin/package comparison (documentation-level; verify current versions and licenses before install; nothing installed)

| Option | Maintenance / current state (as of audit knowledge) | Latency for short SFX | Size / effort | Fit for this app |
|---|---|---|---|---|
| **audioplayers 6.8.1** (installed) | Actively maintained Flutter plugin; `audioplayers_android 5.3.0` wraps Android `MediaPlayer` and `SoundPool` | SoundPool low-latency on Android; MediaPlayer has larger start latency; current path adds 2 channel awaits per play | Already in app; size small (~plugin + platform code); low migration effort | Keep if hot-path awaits removed and SoundPool reuse verified; risk from plugin state issues above |
| **flutter_soloud** | Actively developed SoLoud FFI bindings; cross-platform (Android/iOS/desktop/web) | Native mixing engine designed for games; very low latency; supports many overlapping voices | Adds native library (~few MB per ABI), new FFI init/preload API; medium effort | Good long-term if many SFX/voices or music crossfade needed; overkill for 18 small SFX at first |
| **just_audio** | Mature ExoPlayer/AVPlayer wrapper, mostly music/streaming | Not built for rapid overlapping one-shot SFX; start latency higher than SoundPool/SoLoud; `audio_session` usually needed | Small Flutter layer, native ExoPlayer; medium effort | Not recommended for SFX; could be used for music only, but adds another dependency |
| **Native SoundPool via small custom plugin** | Full control, small code | Lowest latency, no Dart channel per play if batched | Requires Android/iOS native code; higher effort/maintenance | Not needed unless plugin issues persist after simple fixes |

**Recommendation (not installed):** first fix the path in audioplayers (drop awaiting `setVolume`, reduce channel round trips, fix lowLatency reuse or use `mediaPlayer` for non-rapid roles). If phone testing still shows delay/missing sounds, evaluate `flutter_soloud` for SFX while keeping audioplayers for music. Do not add `just_audio` for SFX.

## 6. Rules and validations

- A tap triggers one sound; rapid taps within 40 ms behavior is decided (not silently dropped without intent).
- Each SFX is audible every time its button/action fires, including after the first use, after backgrounding/resume, and after settings toggle.
- Play path does not perform two serial platform calls; first play uses preloaded source; no `setSource` per play.
- Music duck/unduck and sfx-off still stop sounds cleanly; preload failure degrades gracefully.
- Device test: tap-to-first-sample logged; audible check on phone for tap, place, tileGreen, win, lose, hint, clear.

## 7. Tests to add

- Unit tests with a fake `SoundPlayer`: play called once, not awaited by UI; rate limit behavior for tap/place; preload sets source/volume once; stopAll on suspend.
- Integration/device test (`integration_test/audio_flow_test.dart` updated) with timestamps for tap → `AudioPlayer.play` call return and logcat first frame; repeat each SFX twice on same player to catch lowLatency reuse.
- Manual phone checklist: rapid double tap, place same die twice, background/resume, toggling SFX, music crossfade on Home/Game/Complete.

## 8. Risks and side effects

- Changing `PlayerMode` from lowLatency to mediaPlayer can increase latency and resource use; changing to SoLoud adds binary size and platform channels.
- Removing rate limit may cause loud overlapping sounds; keep a small guard if needed.
- Parallel preload may spike channel/memory usage at startup; 40 players already exist.
- Plugin update may be needed; plugin version change touches Gradle/Android build (currently blocked by cache issue on this machine).

## 9. Open questions

- Can you run a phone audio check once the fix is in? I cannot hear audio and could not build the emulator integration test.
- Is the 40 ms rate limit wanted for rapid taps, or should each tap play?
- Are you open to replacing audioplayers with flutter_soloud if the simple fix does not remove the delay on a real phone?
