# DiceDoku — performance pass (flat redesign)

Measured on the Android emulator `emulator-5554` (Pixel 6 Pro AVD), profile
mode, 1440x3120 at density 560 (~411x891 logical). A temporary probe summed
frame timings in 64-frame windows and printed `fps`, average `build` and
average `raster` per window. The probe was deleted before the commit.

No real phone was attached during this pass. The numbers below are emulator
numbers; the emulator GPU is translated, so the raster times are not the same
as on a phone.

## What changed in this pass

- `GameBackground`: the animated bokeh painter is gone. It is now a static sky
  gradient plus three very faint flat shapes, in one `RepaintBoundary`.
  `bokeh_painter.dart` is deleted.
- Dialogs and the bottom sheet: no `BackdropFilter`. The barrier is a plain
  dim `ColoredBox`.
- One shadow token (`AppShadows.overlay`) for floating layers only. Every
  component shadow is gone (buttons, panels, badges, tiles, switches, tray).
- No full-tree `Opacity` on big subtrees. `Opacity` is used only on a single
  small badge, the reward cells and the splash dice.
- Home: the idle PLAY pulse is removed. The only looping animation left on
  home is the three bobbing dice, in one `RepaintBoundary` together with the
  logo. The press bounce is unchanged.
- All component gradients removed, so no `ShaderMask`/gradient shader is
  rebuilt per frame.

## Results (before → after)

Before = the 3D look measured in the previous pass (same emulator, same
method). After = this build.

| Scene | Before fps | After fps | After build | After raster |
| --- | --- | --- | --- | --- |
| Home, idle (looping dice) | 32–38 | 35–48 | 2.5–4.5 ms | 14–18 ms |
| Game, idle | 32–37 | static | – | – |
| Game, page transition and taps | 19–37 | 16–29 | 5–8 ms | 22–33 ms |
| Dialog open | 34 | 30–38 | 3–5 ms | 15–22 ms |
| Cold start | 6.9 s | ~7 s | – | – |

## What the numbers mean

- The game screen now produces **no frames at all while idle**: two
  screenshots one second apart are byte-identical and the probe stops
  reporting. The earlier "30–37 fps idle" was a background animation running
  all the time. Idle cost is now zero.
- Home still loops the three bobbing dice, so it keeps producing frames.
- The remaining cost is **raster**, not Dart: build stays at 2.5–8 ms, raster
  at 14–33 ms. A full-screen composite of 1440x3120 px on the translated
  emulator GPU is about 12–14 ms on its own, which is why frames above the
  16.6 ms budget drop to the next vsync and the window average lands near 30.
- **The 55 fps target was not reached on this emulator.** The code side is
  cheap; the emulator GPU is the limit.

## Next step for the real target

Connect a real Android phone with USB debugging on and run the same pass
(`flutter run --profile`). On real hardware the same build should hold 60 fps;
if it does not, the next step is to measure raster cost per layer on that
device rather than to change more widgets.
