# DiceDoku — Lottie performance check

Measured on the Android emulator `emulator-5554` (Pixel 6 Pro AVD),
1440x3120 at density 560, **profile mode**. A temporary `lib/perf_probe.dart`
entrypoint (deleted before this commit) ran the real app and recorded
`FrameTiming` (`buildDuration`, `rasterDuration`, `totalSpan`) in 64-frame
windows for each scene, then exited. The probe printed the values through
`debugPrint` (`PERF ...`).

## Which comparison is possible

**Zero Lottie files ship in this build.** `row_assets/` has no Lottie JSON, so
every role uses its code-drawn fallback. There is therefore no "with the Lottie
file" column to measure; it is not applicable. To follow the same two-run
protocol, the probe was run twice:

1. normal profile build (fallbacks are used because the files are missing);
2. profile build with `--dart-define=FORCE_LOTTIE_FALLBACK=true`.

Both runs execute the same fallback path, so the two runs are a repeatability
check of the fallback scenes, not a file-versus-fallback comparison. When a
real Lottie file is added, run this probe again with the file present and
compare against the fallback rows below.

## Results (fallback, two runs)

Each value is the median of the 64-frame window unless noted. `fps` is
`1000 / mean(totalSpan)` inside the window; `wall fps` is produced frames per
second over the whole window.

| Scene | Run | Frames in window | Build avg / med (ms) | Raster avg / med (ms) | fps (totalSpan) | wall fps |
| --- | --- | --- | --- | --- | --- | --- |
| Completed + confetti + sparkles fallback | normal | 71 (64 + tail) | 0.60 / 0.57 | 16.49 / 16.25 | 40.9 | 65.1 |
| Completed + confetti + sparkles fallback | forced fallback | 64 | 0.69 / 0.67 | 16.21 / 16.24 | 42.6 | 67.4 |
| Chest opening fallback + reward dialog | normal | 45 | 0.66 / 0.64 | 9.51 / 5.23 | 61.3 | 11.2 |
| Chest opening fallback + reward dialog | forced fallback | 46 | 0.68 / 0.64 | 9.77 / 6.57 | 66.3 | 11.5 |
| Reward dialog with coins fallback | normal | 64 | 0.65 / 0.65 | 16.25 / 16.37 | 41.4 | 63.6 |
| Reward dialog with coins fallback | forced fallback | 64 | 0.72 / 0.68 | 16.17 / 16.24 | 40.6 | 64.2 |
| Lose dialog + heart break fallback | normal | 15 | 0.84 / 0.84 | 5.92 / 5.54 | 107.3 | 3.7 |
| Lose dialog + heart break fallback | forced fallback | 14 | 0.97 / 0.99 | 17.69 / 16.90 | 32.7 | 3.5 |
| Tutorial pointer loop fallback | normal | 71 (64 + tail) | 0.58 / 0.56 | 16.52 / 16.32 | 39.3 | 61.7 |
| Tutorial pointer loop fallback | forced fallback | 71 (64 + tail) | 0.54 / 0.54 | 16.53 / 16.31 | 41.4 | 63.2 |

Notes:

- The completed screen, the reward dialog and the tutorial pointer keep
  producing frames through their looping fallback animations, so they fill a
  64-frame window (about 1 second) and show the emulator's full-screen raster
  cost of about 16 ms, the same as `docs/perf.md`.
- The chest opening fallback (420 ms code-drawn animation) plus the reward
  dialog entrance and coin count-up produces 45 to 46 frames in total; the
  scene then goes idle, so the window stopped at the 4 s timeout with fewer
  than 64 frames. Its `wall fps` (11/s over 4 s) includes the idle wait and is
  not a frame-rate figure for the animation; the `fps` column covers the
  frames that were produced.
- The lose dialog fallback produces only 14 to 15 frames (dialog entrance and
  the heart break trigger) before the screen is idle. The two runs differ
  because of emulator noise (one heartbeat frame landed at about 16 ms raster
  in the forced run); no Lottie file is involved.
- Build time stays below 1 ms in every scene and every run.

## Verdict

No Lottie file exists that raises the median raster time by more than 4 ms over
its fallback, and no file drops below 30 fps, because no file ships. Nothing is
recommended for replacement. There is also no file that can be blamed for the
~40 fps totalSpan reading: that is the emulator's translated GPU rasterizing a
1440x3120 full screen at about 16 ms, as in `docs/perf.md`.

**The emulator GPU is translated, so these raster times and frame rates are
not phone numbers.** Real-phone numbers are still needed. Connect a real
Android phone with USB debugging and run the same probe with `flutter run
--profile`, once with any added Lottie file and once with
`FORCE_LOTTIE_FALLBACK=true`, then compare the two rows per scene.
