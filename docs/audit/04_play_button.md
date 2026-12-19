# 04 — PLAY button animation

## 1. What I reported (shortened)

Inventory the current pulse/scale behavior of the PLAY button and the shared GameButton press animation; list what animation options already exist in the code base and the cost.

## 2. Current behavior

- **PLAY button** (`home_page.dart:213-247`): `_PlayBlock` returns a 240-wide `GameButton(label: homePlay, size: GameButtonSize.large)`. Comment at line 224: "No idle pulse on purpose: the button still bounces when pressed, and the only looping animation left on this screen is the three dice." No idle controller on PLAY; any continuous motion on Home comes from `_FloatingDice` and `HeartIndicator`/toast.
- **GameButton** (`lib/shared_widgets/buttons/game_button.dart:37-150`): mixin `PressableScale` gives:
  - press down: `animateTo(1)`, duration `AppDurations.instant` = 90 ms, curve `AppCurves.pressDown` = `Curves.easeOutQuart` (`pressable.dart:38-44`);
  - press up: `animateBack(0)`, duration `AppDurations.base` = 180 ms, curve `AppCurves.bounce` = `Cubic(0.18,1.62,0.42,1.0)` (overshoot);
  - cancel: `animateBack(0)`, duration `AppDurations.fast` = 140 ms, curve `AppCurves.smooth` (`pressable.dart:52-58`).
  - visual: scale `1 - 0.05*progress` (0.95 at full press), fill lerped toward navy (darken ~16%, `_pressedFill` at `game_button.dart:161`); semantics button; haptic tap on press via `uiFeedbackProvider.tap()`.
- **Other buttons**: `BoosterButton`, `IconGameButton`, `HomeRoundAction`, `SettingsRow` switches reuse `PressableScale`/shared controls; `GameButton.watchAd` is a gold variant with play icon.
- **Existing animation inventory** (for reuse):
  - `StaggeredEntrance` (`shared_widgets/motion/staggered_entrance.dart`): 60 ms delay/index, `AppDurations.slow` 320 ms, slide 16 px + fade + scale 0.92→1 with `AppCurves.pop`; `animate=false` renders instantly.
  - `AppCurves` (`core/theme/app_curves.dart`): `pop` (overshoot), `bounce`, `squash`, `smooth` (easeOutCubic), `settle` (easeOutQuint), `pressDown` (easeOutQuart).
  - `AppDurations` (`core/theme/app_durations.dart`): instant 90, fast 140, base 180, medium 240, page 280, slow 320, dialog 300, toast 260/2200, sheet 320, pulse 900, count 450, liftUp/Down 150/170, dieGlide 100, dieFlyBack 160.
  - `GameLottie`/`LottiePolicy` (`shared_widgets/lottie/`): plays Lottie with fallback builder; respects reduceMotion; assets are currently missing (fallbacks used — logs show `Unable to load asset` for confetti/sparkles/chest_open).
  - `ConfettiLayer`, `TutorialHandPointer` (900 ms bob, `AppDurations.pulse`), `HeartIndicator` pulse/break, `DiceWidget` lift/land/shake/poof (`dice_animations.dart`, `DieLift`), `CoinIndicator` tween (`count` 450 ms), `GameLoader` spinner/shimmer.
  - `GameLottie`/Flutter `AnimationController` costs: one ticker while animating; `RepaintBoundary` isolates repaint; no new package needed. A repeating PLAY pulse would add one extra ticker + repaint per frame, ~1 layer.
- **Reduce motion**: Home's `animate = !settings.reduceMotion` passed to StaggeredEntrance and `_FloatingDice`; the setting is removed in issue 20 and should become system `MediaQuery.disableAnimations`.

## 3. Root cause

PLAY has no idle animation because `_PlayBlock` deliberately omits it (`home_page.dart:224`). The only shared button animation is the press scale/bounce in `PressableScale` (`pressable.dart:11-44`). Any pulse must be added at `_PlayBlock`/`GameButton` level and respect motion policy.

## 4. Evidence

- Level: **CODE-ONLY** (cannot see motion). No timing capture of button animation was run; durations/curves are static constants above.
- Relevant screenshots: `screens/home_golden_420x900.png` (static frame).

## 5. What the fix would need (options, not code)

- Option A — press only (current): zero idle cost, consistent with game buttons; recommended if no motion is required.
- Option B — gentle idle scale pulse on PLAY: add one `AnimationController` in `_PlayBlock` (duration around 900 ms–1.6 s, scale 1.0↔1.03 with `AppCurves.smooth`), wrap only the PLAY `GameButton` in `RepaintBoundary`, stop when off-screen/reduce motion; merge with press scale by multiplying factors so press still works.
- Option C — one-shot entrance highlight (shine/shadow) using existing `Tween`/`CustomPainter`; no looping ticker.
- Reuse `GameButton` press animation; do not add an animation package; keep `PressableScale` unchanged.
- If B: pause ticker when route not current (`TickerMode`/`didChangeDependencies`), respect system disable-animations (issue 20), and avoid rebuilding whole Home (scope `AnimatedBuilder` to the button).
- Add golden/static test hook to disable animation in tests; existing golden tests assume no idle ticker, so add a flag/`TickerMode` or drive controller value 0 when animations disabled.

## 6. Rules and validations

- Press down still shrinks to 0.95 and darkens; release bounces; tap triggers the same action/haptic/sound once.
- Idle animation (if chosen) does not block taps, does not change layout/size, does not run in reduce-motion/background/hidden routes.
- No continuous animation other than intended; no new dependency; material tap target and 240×64 size unchanged.
- Tests stay deterministic (golden frames at tick 0 or animation disabled).

## 7. Tests to add

- Widget test for PLAY tap still calls `startLevelWithHeartGate`/navigates to current level (and opens NoHeartsDialog at 0 hearts).
- If pulse added: test controller repeats, stops when `MediaQuery.disableAnimations`/motion off, and scales between 1.0 and chosen max at fixed `pump` times.
- Golden/pump test verifying press scale at down/up.

## 8. Risks and side effects

- A looping pulse adds a continuous frame callback on Home (battery/GPU) and can cause golden tests to time out with pending tickers unless disabled in tests.
- Competing with `_FloatingDice` and `StaggeredEntrance` could make Home busy visually; small amplitude is needed.
- Modifying `GameButton` instead of `_PlayBlock` would affect all buttons in the app.

## 9. Open questions

- Do you want an idle pulse on PLAY? Recommendation: a very small 1.0–1.03 scale pulse over ~1.4 s, or keep press-only if the three dice already provide motion.
- Should the pulse be infinite or only the first few seconds after Home opens?
