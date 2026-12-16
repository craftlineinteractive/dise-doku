# DiceDoku — Lottie layer plan

Status: Step 0 (plan). One animation package only: `lottie` 3.7.0 (already in
`pubspec.yaml`). No second animation package is added.

At the time of writing no Lottie JSON exists under `row_assets/` (`row_assets/lottie/`
is absent and `row_assets/` holds zero `.json` files). All seven roles therefore
start on their existing code-drawn fallback. The layer is built so a valid file
dropped into `assets/lottie/` is picked up with no code change.

## Architecture

```
caller (flow)            GameLottie                 LottieCache / policy
------------             ----------                 --------------------
trigger / route  ---->   resolve role  ---------->  LottieCache.composition(role)
                         (assetPath)                memoized Future per role
                                                        |
                                     null / error / >150 ms loading
                                        |               |
                                        v               v
                               fallbackBuilder     composition ready
                               (static fallback)        |
                                        |          reduce motion? -> final frame
                                        |          concurrency slot? no -> static frame
                                        |               |
                                        +-------> AnimationController (vsync)
                                                  duration = min(file, role cap)
                                                  once / loop per role
                                                        |
                                                  onCompleted (once, exactly once)
```

ASCII flow: `trigger -> GameLottie(role) -> [LottieCache hit ? play with controller : fallbackBuilder] -> onCompleted -> flow continues`.

- Callers decide the flow and the timing. `GameLottie` holds no business logic.
- `fallbackBuilder` is always the existing code-drawn widget; it is shown when
  the composition is null, still loading after 150 ms, or forced (reduce motion
  for loop roles, concurrency limit, debug force-fallback flag).
- `onCompleted` fires exactly once for a once-role: at the end of the file, on
  the next microtask when the fallback / static frame is used, or from a safety
  timer at `duration + 500 ms`. No flow waits on an animation that is not playing.
- `LottieCache` never throws: a missing or invalid file returns `null` and logs
  one warning per role.
- `LottiePolicy` caps concurrent playing animations at 2 (loops count). Extra
  requests fall back to the static final frame / fallback builder.
- Reduce motion (existing `settingsProvider.reduceMotion`) skips playback:
  once-roles show the final frame (or the fallback's static state), loop roles
  show a still frame, `onCompleted` fires immediately.

## Files

New:
- `lib/shared_widgets/lottie/lottie_role.dart` — `LottieRole` enum (7 roles):
  `assetPath`, `playMode`, `maxDurationMs`, `isOptional`.
- `lib/shared_widgets/lottie/lottie_cache.dart` — `LottieCache`, memoized
  `Future<LottieComposition?>` per role, `preload(roles)`, one warning per
  failed role, `lottieCacheProvider`.
- `lib/shared_widgets/lottie/lottie_policy.dart` — pure policy helpers
  (reduce-motion decision, static-frame decision) + concurrency notifier
  (`lottiePolicyProvider`, max 2).
- `lib/shared_widgets/lottie/game_lottie.dart` — `GameLottie` widget.
- `tool/check_lottie.dart` — pure Dart validator for `assets/lottie/`.
- `lib/features/dev_gallery/lottie_lab_page.dart` — debug-only `/dev/lottie-lab`
  with per-role status, preview, play, loop, frame scrub slider, force fallback,
  reduce motion, background toggle, live concurrency counter.
- `test/lottie/` — unit, widget, golden and integration-point tests.

Changed:
- `lib/core/constants/app_assets.dart` — real `Lottie` paths for the 7 roles.
- `lib/core/routing/app_routes.dart`, `app_router.dart`,
  `lib/features/dev_gallery/dev_gallery_screen.dart` — lab route and link.
- Integration points: `confetti_layer.dart`, `level_complete_page.dart`,
  `reward_dialog.dart`, `lose_dialog.dart`, `no_hearts_dialog.dart`,
  `tutorial_overlay.dart`, `clear_decoys_tutorial.dart`, `game_page.dart`
  (preload calls only).
- `assets/credits/CREDITS.md`, `docs/lottie_assets.md`,
  `docs/lottie_performance.md`, `task_plan.md`, `progress.md`.

No files deleted.

## Limits found in lottie 3.7.0 (read from the package source)

- **Parsing is on the UI thread by default.** `AssetLottie.load()` (and
  `MemoryLottie`) call `LottieComposition.fromByteData` synchronously unless
  `backgroundLoading: true` is passed; then `compute(parseJsonBytes, ...)` runs
  the parse in an isolate. Decision: load with `AssetLottie(..., backgroundLoading: true)`
  and `rootBundle.load` (which is asynchronous I/O) so parsing never blocks a frame.
- **Loading is async.** `AssetLottie.load` returns a `Future`; there is a frame
  gap before the composition exists, which is why `GameLottie` shows the fallback
  after 150 ms.
- **Repeat is not available with a custom `AnimationController`.** In `Lottie`,
  `repeat`/`reverse`/`animate` have no effect when `controller` is non-null; the
  caller drives progress. `GameLottie` owns its controller and uses
  `repeat()` for loop roles and `forward()` + status listener for once roles.
- **Auto-animation throttles to composition fps** (`Lottie.throttleAutoAnimation`,
  disabled inside `flutter test` by default). With our own controller the widget
  rebuilds every vsync; to keep cost low `GameLottie` passes
  `frameRate: FrameRate.composition`? No — `RenderLottie` rounds progress to the
  composition frame rate only through `roundProgress` when a `frameRate` is
  given; `GameLottie` passes `FrameRate.composition` so each composition frame is
  drawn once and no extra frames are needed. Decision: pass `frameRate:
  FrameRate.composition` only when the file's fps is 60 or lower (validator
  enforces <= 60); otherwise leave null.
- **`RenderCache`** (`RenderCache.raster` / `RenderCache.drawingCommands`) is
  opt-in, shared, capped (raster 50 MB) and invalidated on size/config change.
  Docs say it suits short, small, repeatedly played animations. Decision: do
  not use `renderCache` for one-shots (each plays once per screen); it is safe
  for short loops but the memory cost is not justified for a loop of a few
  seconds on a full-screen overlay. Not used. Documented here as the measured
  option if a loop shows a raster cost in `docs/lottie_performance.md`.
- **`LottieBuilder` default adds its own `RepaintBoundary`** (`addRepaintBoundary`
  defaults to true). `GameLottie` already wraps in one `RepaintBoundary`, so it
  passes `addRepaintBoundary: false` and keeps a single boundary.
- **`Lottie` honours ambient `TickerMode`** through its own `_ThrottledTickerProvider`;
  our own `AnimationController` uses the state's `SingleTickerProviderStateMixin`,
  which also mutes its ticker under `TickerMode(enabled: false)` (routes under a
  hidden page). Background pause is handled by `GameLottie` listening to
  `AppLifecycleState` and stopping/resuming the controller.
- **`Lottie` supports wheels, slots, merge paths (opt-in), text, images**; it
  logs warnings for: expressions ("Lottie doesn't support expressions."),
  unsupported matte types, unsupported blend modes, unknown shape types,
  text range units, bodymovin < 4.4.0, and > 4 image layers. The validator
  rejects expressions (`x` key) and 3D layers (`ddd = 1`) up front, and rejects
  raster/embedded images in `assets`, so those warnings never reach the app.
- **No blur/filter added by our code**: no `BackdropFilter`, `ImageFilter` or
  `saveLayer` is introduced; Lottie layers render into the existing boundary.
- **Size/shape**: `Lottie` uses `width`/`height`/`fit`/`alignment` like `Image`;
  without tight constraints a late load changes layout, so `GameLottie` passes
  width/height/fit/alignment through to keep layout stable before the file loads.

## Performance rules

- Preload only, never block: `preload` starts the memoized load; the splash is
  never delayed.
- `preload` calls: `confetti_burst` + `chest_open` when the game page opens;
  `coins_burst` + `heart_break` when a level >= 11 starts; `tutorial_hand` just
  before a tutorial shows; `heart_refill` when `NoHeartsDialog` opens.
- At most 2 animations play at once (`LottiePolicy`); extras show the static
  final frame and complete immediately.
- Each `GameLottie` is `RepaintBoundary` + `IgnorePointer`; never takes taps.
- Controller disposed in `dispose`; no ticker runs when hidden, reduce motion
  is on, or the app is in the background.
- `frameRate: FrameRate.composition` so the painter does not redraw identical
  frames; file cap of 60 fps enforced by validator.
- All files <= 100 KB each, <= 400 KB total, pure vector shapes, transparent
  background.

## Decisions

1. No files available in `row_assets/`: do not invent JSON. Every role uses its
   existing fallback; the validator passes on zero shipped files.
2. A debug flag `--dart-define=FORCE_LOTTIE_FALLBACK=true` (also a provider
   override in tests) forces the fallback path everywhere for the integration
   runs with and without files.
3. No empty gap: the fallback builder is shown from the first frame while the
   composition loads. If the load finishes within 150 ms the animation takes
   over (same slot size, no layout jump); if it takes longer than 150 ms the
   fallback stays for this mount and once-roles complete immediately.
4. `onCompleted` contract: exactly once; immediate microtask when not playing;
   safety timer `duration + 500 ms` for once roles only (loops never complete).
5. Reduce motion keeps a still frame for loop roles (first frame) and the final
   frame for once roles; if the composition is missing the fallback builder is
   used with its static state.
6. Lottie never triggers sound or changes any game state; flows read
   `onCompleted` only where the prompt says (chest open).
