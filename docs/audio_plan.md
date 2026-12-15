# Audio plan

## Package and limits (audioplayers 6.8.1)

- The project uses `audioplayers` 6.8.1. There is no second audio package.
- `AudioPlayer.global.setAudioContext(ctx)` configures the shared platform
  context once at audio init. Per-player `setAudioContext` is not called, so the
  global context stays in force.
- `PlayerMode.lowLatency` is Android only (`SoundPool`). In that mode the
  package does not send duration, position, or completion events.
  `getDuration()` and `getCurrentPosition()` return null. `seek()` is rejected
  except for position 0. One player holds one source. Rate changes apply only
  while a stream is playing. On iOS the mode is ignored: every player uses
  `AVPlayer`.
- `PlayerMode.mediaPlayer` (Android `MediaPlayer`, iOS `AVPlayer`) sends
  duration, position, seek-complete, and completion events. `ReleaseMode.loop`
  loops in the native player and still sends a completion event on every pass.
- `AssetSource` uses `AudioCache` with the default prefix `assets/`. The asset
  path passed to `AssetSource` therefore drops the leading `assets/`; the full
  path stays the project path used by tests and docs.
- `audioplayers` has no audio-interruption callback. Lifecycle changes are read
  from `WidgetsBindingObserver`; a phone call moves the app to `inactive` on
  iOS and pauses music.

## Choices

- SFX pools use `PlayerMode.lowLatency` on Android and media-player playback on
  iOS. Every pool player is preloaded with its chosen file at init. The pools
  need no completion event, position, or seek.
- Music (two players for cross-fade) and jingles (one player per jingle) use
  `PlayerMode.mediaPlayer`, so they have duration, seek, and completion events.
- Audio context: Android `usageType = game`, content type `sonification`, audio
  focus from the policy flag (`none` by default). iOS category `ambient`, which
  respects the silent switch and mixes with other apps.
- All numbers live in `lib/core/audio/audio_config.dart`.
- A sound is swapped in one line in `lib/core/audio/sfx_choices.dart`.
- Failure policy: one warning log, mark the service degraded, keep the game
  playable and silent. No UI path awaits audio except splash preload, which is
  already off the first-frame path.

## Flow

```
game event (controller / dialog / page)
        |
        v
gameEventsProvider (GameEvents: AppGameEvents)
        |                         |
        | sound                   | haptic
        v                         v
audioServiceProvider        uiFeedbackProvider (HapticUiFeedback)
  AppAudioService                 (settings.haptics)
   |-- SfxPool (round-robin, rate limit)
   |-- MusicController (A / B cross-fade, loop, duck, stop fade)
   |-- Jingle players (duck music, play, restore or timeout)
   |-- settings listener (music / sfx)
   |-- lifecycle observer (pause / stop silence / resume)
        |
        v
SoundPlayerFactory -> AudioplayersSoundPlayer (only file that imports audioplayers)

UI widgets -> uiFeedbackProvider (AudioUiFeedback) -> audio + haptics

router -> MusicDirector (trackForLocation) -> AppAudioService.setScreenMusic
```

## Files

```
lib/core/audio/
  audio_config.dart
  sfx.dart
  sfx_choices.dart
  jingle.dart
  music_track.dart
  sound_player.dart
  audioplayers_sound_player.dart
  sfx_pool.dart
  music_controller.dart
  audio_service.dart
  app_audio_service.dart
  music_director.dart
  audio_providers.dart
lib/core/feedback/
  game_events.dart
  app_game_events.dart
  audio_ui_feedback.dart
lib/features/dev_gallery/sound_lab_page.dart
test/audio/
```

## Decisions

- One registry (`AppAssets` plus `Sfx`, `Jingle`, `MusicTrack`) maps every role
  to a bundled path. All alternates are registered and tested.
- The Sound lab and tests use the abstract `SoundPlayer` and `AudioService`, so
  no unit or widget test starts a real audio device.
- Game events are derived in `GameController` with a pure
  `ClueMatchDetector.becameMatched` helper comparing clue progress before and
  after an action. `clueMatched` fires once per completed action and never on
  level start or an undo.
- `heartRefilled` fires only from the foreground ticker sync, never from the
  startup or resume sync.
- `levelFinished` owns the win jingle and the existing finish-hop haptics, so
  the timing stays as it was.
