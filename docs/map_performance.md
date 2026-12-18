# Level map performance and device check

Date: 2026-12-18. Device: `emulator-5554` (sdk gphone64 x86_64, Android 16,
API 36), logical display about 411 x 891 dp. No display size, density or
orientation was changed. `android/gradle.properties` is unchanged in the
commit (`git diff` empty).

## Profile-mode frame windows

Method: a temporary `flutter drive --profile` target on the emulator attached
`SchedulerBinding.instance.addTimingsCallback` and recorded every engine
`FrameTiming` in six windows. The stopwatch window includes the pump loop, so
the fps column is `frames / window`; the build and raster columns are the
average per frame from the engine timings, and p90 is the 90th percentile of
`build + raster`. The probe and its driver were deleted after the run.

Command (Git Bash needs `MSYS_NO_PATHCONV=1`):

```
MSYS_NO_PATHCONV=1 flutter drive --profile \
  --driver=test_driver/map_perf_driver.dart \
  --target=integration_test/map_perf_test.dart \
  -d emulator-5554 --dart-define=INITIAL_ROUTE=/home
```

| Window | Frames | Window ms | FPS | Avg build ms | Avg raster ms | p90 build+raster ms |
| --- | --- | --- | --- | --- | --- | --- |
| Idle at level 7 (pulsing current node) | 124 | 4149 | 29.9 | 1.19 | 1.76 | 3.36 |
| Slow scroll, +800 dp over 1.6 s | 112 | 3649 | 30.7 | 1.25 | 1.73 | 3.38 |
| Fast fling level 1 -> 5000 | 75 | 2418 | 31.0 | 4.67 | 2.51 | 9.56 |
| Three-hop walk (1 -> 4) | 79 | 2595 | 30.4 | 1.08 | 1.78 | 3.43 |
| Section unlock moment (100 -> 101) | 212 | 7097 | 29.9 | 1.49 | 2.40 | 4.70 |
| Lucky spot collect | 57 | 1898 | 30.0 | 1.32 | 1.77 | 3.49 |

Notes on the windows:

- Every window is paced at about 30 fps on this emulator, including idle. The
  work per frame stays well inside one 33 ms frame: average build is
  1.08 to 4.67 ms, average raster is 1.73 to 2.51 ms.
- The fast fling is a programmed fling, not a finger gesture: 72 frames move
  the scroll offset from level 1 to level 5000 on a decelerating curve, so
  chunks, backgrounds and path pictures are built and cached along the way.
  It has the highest build average (4.67 ms) and the highest p90 (9.56 ms).
  That is the lazy chunk build cost; average frames still fit the budget.
- The slow scroll is a real `animateTo` of 800 dp over 1.6 s.
- The walk window starts when the map opens with `mapSeenLevel = 1` and
  `currentLevel = 4`; the section unlock window opens at 101 with seen 100
  and covers the 320 ms hop, the 450 ms gate slide, the banner and the
  confetti. The lucky spot window starts at the tap and covers the 520 ms
  burst.
- Motion is checked with timeline math and widget tests (`map_walk_test.dart`,
  `map_controller_test.dart`, `map_chunk_test.dart`, `map_reduce_motion_test.dart`).
  It was not reviewed frame by frame as a video, so "looks smooth" is not
  claimed. Real-phone motion is still unverified.

## Chunk and cache checks

- `map_page_test.dart` jumps across the 1000 chunks at levels 1, 9800, 1200,
  7600, 300, 10000, 2500 and 5000 and asserts the live `MapChunk` count stays
  in 1..8 after every jump.
- The background picture cache is an LRU of 12 per `(section, chunk, width)`
  and is covered by `section_palette_contrast_test.dart`.
- There are no gradients on shapes, no blur, no `BackdropFilter` and no
  `saveLayer` on the map. Each chunk is one `RepaintBoundary`.

## Release APK size

| Build | Command | Size | Change |
| --- | --- | --- | --- |
| Purchases release baseline | `flutter build apk --release --dart-define=PURCHASE_MODE=store` | 69,161,432 bytes (65.96 MiB) | reference |
| Level map release | `flutter build apk --release --dart-define=PURCHASE_MODE=store` | 69,784,024 bytes (66.55 MiB) | +622,592 bytes (+0.59 MiB) |

The map adds no packages; the growth is Dart code, the 24 English fallback
ARB strings and their generated localizations, and the extra icons.

## Screenshots on the device

Captured on `emulator-5554` in debug mode with a temporary
`flutter drive` screenshot target (surface converted to an image, PNG bytes
written to `docs/reference/`); the target and its driver were deleted after
the run. The debug build loads the AdMob **test** banner, so a test banner is
visible at the bottom of several shots. Display size, density and orientation
were not changed.

| File | What it shows |
| --- | --- |
| `map_home.png` | Home with the new Map action (flag icon) first in the action row, Reward with its red dot, Shop and No ads. |
| `map_level_1.png` | `/levels` at level 1: node 1 current with the avatar, locked nodes 2 to 6, progress pill `0/100` and `0/3`. |
| `map_level_7.png` | Level 7 current; completed nodes 4 to 6 with stars on the left side of the road. |
| `map_levels_100_103.png` | Section boundary around levels 100/101: section 1 green nodes 100 and below, wooden gate `2`, section 2 nodes 101 to 104, header `Section 2`. |
| `map_level_250.png` | Section 3 (Sunny Meadow variant) with completed nodes 245 to 249 and current 250. |
| `map_level_5000.png` | Section 50/51 boundary: dark night variant below, pink variant above, section gate `51`, current 5000 at 62 percent, completed 4999 and 4998 with stars. |
| `map_level_10000.png` | Top of the map: section 100, `99/100`, completed 9999 and 9998, current 10000 with the chest badge, empty top cap above. |
| `map_lucky_collected.png` | Lucky spot just tapped: golden pip burst, header lucky counter at `1/3` and the dim marker left behind. |
| `map_start_sheet.png` | Level start sheet on level 5: `Level 5`, three empty stars, one big Play button; no chest note. |
| `map_section_banner.png` | Section unlock moment: gate halves sliding apart, navy pill `Section 2 / Sandy Shore` at the top and flat confetti. |

All ten screenshots were viewed. The first capture showed a real contrast
problem: the header title used navy on the dark sections 50 and 100. The fix
in this step adds an optional `PageHeader.titleColor`, the map passes the
theme's `titleOnBackground` (white on dark, black on light) and the pill uses
a light translucent fill on dark themes. The screenshots above were captured
again after the fix, and `map_page_test.dart` checks the title colour and
4.5:1 contrast for the dark section 51 header.

## Limits

- Numbers come from the Android emulator with a translated GPU; they are not
  phone numbers. A real-phone pass with `flutter run --profile` is still the
  next check.
- iOS was not built on this Windows machine.
- The debug screenshots include the AdMob test banner; a release build with
  real ad IDs or no-ads would not show it.
