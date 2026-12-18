# Level map plan

## Goal

Bring back `/levels` as a flat, game-style level map: 10000 levels, 100
sections of 100 levels, level 1 at the bottom, level 10000 at the top.

## Architecture

- `lib/features/map/domain/` is pure Dart (only `dart:ui` types):
  - `map_config.dart` holds every number.
  - `path_geometry.dart` holds the node centres, chunk bounds, section and
    chunk math, and the cubic spline points.
  - `section_theme.dart` holds the 10 base themes and the deterministic
    palette for all 100 sections.
  - `lucky_spots.dart` holds the deterministic 3 spots of a section.
  - `map_node_state.dart` maps a level and the profile to a node view state.
- `lib/features/map/application/` holds the Riverpod controller and providers:
  scroll target, selected node, walk request, lucky spot taps.
- `lib/features/map/presentation/` holds the page and the flat painted
  widgets.
- `lib/features/dev_gallery/map_lab_page.dart` is the debug-only map lab.

## Layout in one chunk

```text
 scroll coordinate (from the bottom of the list)
 ^
 |   chunk c+1 (10 levels)        item index c+2
 |   +------------------------+   top
 |   | gate half (join)       |
 |   | node level 10c+10      |   local y = 46
 |   | node level 10c+9       |   local y = 138
 |   | ...                    |
 |   | node level 10c+1       |   local y = 874
 |   | gate half (join)       |
 |   +------------------------+   bottom
 |   chunk c (10 levels)          item index c+1
 |   start cap                    item index 0
 +--------------------------------------------------> bottom of map (level 1)
```

`ListView.builder(reverse: true, itemExtent: chunkHeight)`:

- item 0 = bottom start cap
- item 1..1000 = chunk 0..999
- item 1001 = top "all levels completed" cap

A chunk is 10 levels tall: `chunkHeight = 10 * verticalStep = 920 dp`.
Only chunks in the viewport plus `cacheExtent = 920` are built, so at most
about 5 chunks are alive at once on a phone (well under the target of 8).
Each chunk is one `RepaintBoundary`.

## Path math

For level `n` (1..10000), with `i = indexInSection(n)` and
`section = sectionOf(n)`:

```text
phase(section) = section * phaseStep
rawX = 0.5 + waveAmplitude * sin(i * waveFrequency + phase)
       + waveVariation * sin(i * variationFrequency + section * variationPhaseStep)
x = clamp(rawX, marginRatio, 1 - marginRatio) * width
yUp = (n - 0.5) * verticalStep
```

Numbers: `waveAmplitude = 0.30`, `waveFrequency = 0.62`,
`waveVariation = 0.035`, `variationFrequency = 1.73`, `phaseStep = 0.37`,
`variationPhaseStep = 0.41`, `marginRatio = 0.10` (so the node stays inside
`[0.10 * width, 0.90 * width]`), `verticalStep = 92 dp`.

At width 420:
- `i = 0`: `x = 420 * (0.5 + 0 + 0.035 * sin(section * 0.41))` ~ 210 dp
- `i = 1`: `x = 420 * (0.5 + 0.30 * sin(0.62 + 0.37) + ...)` ~ 371 dp
- `i = 25`: wave crosses the middle and clamps to the 0.10 margin at most.

`yUp` is measured from the bottom of chunk 0. Content coordinate from the
bottom of the list is `startCapHeight + yUp`. Screen y in a reverse viewport of
height `H` at scroll offset `s` is:

```text
screenY = H + s - (startCapHeight + yUp)
```

Initial offset for the current level at 62% of the viewport:

```text
s0 = startCapHeight + yUp - H * 0.38, clamped to [0, maxScroll]
```

### Spline

For each segment `i -> i+1`, Catmull-Rom converted to a cubic Bezier:

```text
p0 = P(i), p1 = P(i+1)
c1 = p0 + (P(i+1) - P(i-1)) / 6
c2 = p1 - (P(i+2) - P(i)) / 6
```

The road is drawn twice: a wide round stroke (width 34) and a lighter inner
dashed stroke (width 6, dash 18, gap 16). The traveled overlay uses the same
two strokes in the theme's brighter traveled colour for every segment whose
higher endpoint is `<= currentLevel`.

## Performance rules

- No widget per static decoration; background and decor are one `ui.Picture`
  cached per `(section, chunk, width)` in an LRU of 12.
- No gradients on shapes, no blur, no `BackdropFilter`, no `saveLayer`.
- Every chunk is its own `RepaintBoundary`; the page has one shared
  `AnimationController` for idle pulse, avatar bob, sparkles and gates.
- Node widgets are only built for the 10 nodes of a built chunk.
- The header section title and progress use a `ValueNotifier`, not
  `setState`, on every scroll frame.
- The hover board and hover styles are solid flat fills.

## Files

```text
lib/features/map/domain/map_config.dart
lib/features/map/domain/path_geometry.dart
lib/features/map/domain/section_theme.dart
lib/features/map/domain/lucky_spots.dart
lib/features/map/domain/map_node_state.dart
lib/features/map/application/map_controller.dart
lib/features/map/application/map_providers.dart
lib/features/map/presentation/pages/level_map_page.dart
lib/features/map/presentation/widgets/map_chunk.dart
lib/features/map/presentation/widgets/map_background_painter.dart
lib/features/map/presentation/widgets/map_path_painter.dart
lib/features/map/presentation/widgets/map_node.dart
lib/features/map/presentation/widgets/map_avatar.dart
lib/features/map/presentation/widgets/section_banner.dart
lib/features/map/presentation/widgets/section_gate.dart
lib/features/map/presentation/widgets/level_start_sheet.dart
lib/features/map/presentation/widgets/go_to_current_button.dart
lib/features/map/presentation/widgets/lucky_spot_widget.dart
lib/features/dev_gallery/map_lab_page.dart
test/map/...
integration_test/map_flow_test.dart
```

## Tests

- Unit: geometry determinism, x margin, y order, continuity, chunk round
  trips, section boundaries; 100 themes distinct and AA contrast; lucky spot
  determinism and rules; node state; profile v3 -> v4; controller and walk
  timeline math; start gate at levels 10 and 11.
- Widget: existing sizes only (360x640, 390x844, 430x932) plus 420x900 for
  goldens, text scale 1.0 and 1.3; current level visible for levels 1, 7, 100,
  101, 250, 5000, 10000, 10001; scroll header update; locked toast; start
  sheet and Play navigation; NoHeartsDialog at 0 hearts on 11+; go-to-current;
  lucky spot; walk with fake ticker; section unlock; reduce motion; Home Map
  button; live chunk count.
- Goldens: 13 theme goldens, map start, section boundary, current node with
  stars on the left, start sheet, section banner.
- Integration: five flows on `emulator-5554` (fresh level 1 -> 2, section 99
  -> 101 unlock, lucky spot persistence, locked toast, no hearts at 11).
