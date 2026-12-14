# Die lift and recessed wells — plan

Scope: only the empty cell look, the die that sits in a well, and the lift of a
die that the player picks up or drags. Rules, levels, clue colours, top bar,
boosters, banner and layout sizes do not change.

## Numbers as tokens

All of these live in `BoardMetrics` / `DieLift`; no widget hard-codes a number.

| Token | Value | Meaning |
| --- | --- | --- |
| `wellShadowRatio` | 0.07 | thickness of the top and left inner shadow, share of the cell |
| `wellShadowAlpha` | 0.28 | navy-grey at the rim, fading to 0 |
| `wellHighlightRatio` | 0.025 | thickness of the bottom and right inner highlight |
| `wellHighlightAlpha` | 0.55 | white at the rim, fading to 0 |
| `dieRimRatio` | 0.035 | even ring of well floor left around a die |
| `lipRestRatio` | 0.035 | beige side thickness of a resting die |
| `lipLiftGain` | 0.055 | extra side thickness at full lift |
| `liftScaleGain` | 0.12 | die scale at full lift (1 + 0.12) |
| `liftRiseRatio` | 0.22 | rise at full lift, share of the die size |
| `shadowWidthRatio` | 0.55 | ground shadow width, share of the die |
| `shadowHeightRatio` | 0.10 | ground shadow height |
| `shadowAlpha` | 0.20 | centre opacity at full lift |

Timing: lift up 150 ms (`AppCurves.pop`), put down 170 ms (ease out) with a
6% scaleY dip near the end, place flight 100 ms, fly back 160 ms. Cancel slop
is Flutter's `kTouchSlop` (about 18 dp), because the drag uses the standard
pan gesture.

## Files

- `lib/features/game/presentation/painters/board_metrics.dart` — the well and
  rim ratios, plus `dieInCell`.
- `lib/features/game/presentation/painters/cell_painter.dart` — the well floor
  plus inner shadow and highlight, recorded once per cell size and fill colour
  into a `ui.Picture` and reused by every cell.
- `lib/features/game/presentation/painters/die_lift.dart` — the lift math
  (scale, translate, lip, shadow) as pure functions.
- `lib/features/game/presentation/painters/die_painter.dart` — the beige side
  lip under the face, thicker as the lift grows.
- `lib/features/game/presentation/painters/die_shadow_painter.dart` — the
  elliptical ground shadow, a cached radial shader.
- `lib/features/game/presentation/widgets/lifted_die.dart` — one reusable
  animated die: shadow on the surface, die scaling and rising above it.
- `lib/features/game/presentation/widgets/board_cell.dart` — die inset by the
  rim, empty well under a lifted die.
- `lib/features/game/presentation/widgets/dice_tray.dart` — the selected slot
  lifts instead of showing an accent fill; the count badge stays put.
- `lib/features/game/presentation/widgets/dice_widget.dart` — the face and lip,
  no box shadow.
- `lib/features/game/presentation/widgets/board_view.dart`, `dice_tray.dart` —
  drag callbacks and board geometry.
- `lib/features/game/application/game_controller.dart` — explicit `placeAt`,
  `moveTo`, `removeAt`, `lift`, `settle`, `clearLift` that call the existing
  engine actions; undo and restart clear the lift.
- `lib/features/game/presentation/pages/game_page.dart` — drag owner: one
  floating die, hold highlight, drop resolution, app pause clears the lift.
- `lib/features/game/presentation/widgets/cell_drop_target.dart` — reports the
  cell rect so the drag layer knows where a die may land.
- `lib/features/dev_gallery/sections/game_visuals_section.dart` — a debug-only
  "Die lift lab": a slider for t and resting / lifted tray dice.

## How drag works

1. A pan on a tray slot or on a non-locked board die starts one `_DragDie`
   record (value, kind, size, source cell or slot, pointer).
2. A board die is lifted through the existing `tapCell` pick-up, so its well
   shows the empty floor while the drag runs. Tray dice stay in the tray.
3. The floating die is drawn in the page's floating layer, lifted to t = 1,
   offset half a die above the finger, with its own ground shadow.
4. `BoardGeometry` maps the finger to a cell; empty and playable shows the
   valid tint, occupied, locked or hole shows the invalid tint.
5. On drop the existing engine action runs through the controller: place,
   move, or remove to tray. Any other drop clears the lift and lands the die
   back in its well, with a shake when the target was invalid.
6. One drag at a time. Restart, undo, win, lose and app pause cancel it.

## Tests

- `test/game/die_lift_test.dart` — lift math at t = 0, 0.5, 1; sprite cache key.
- `test/game/die_lift_drag_test.dart` — tap select and deselect, tap place, tap
  a board die then a well (move) and then the tray (return), drag tray to well,
  drag board die to tray, drag outside, locked die, one lift at a time, restart
  cancels a lift.
- Goldens at the existing sizes: empty well, well with die, well with locked
  die, three tray dice with the middle lifted, lifted at t = 0.5.
- `test/game/board_sizing_test.dart` — the die now sits inside its well with an
  even rim instead of filling the cell.

## Measure of done

A die in a well shows the same ring on all four sides; a lifted die scales,
rises, thickens its side and casts a soft shadow that stays on the surface,
while a tray count badge does not move. Taps and drags move dice with the
existing rules and move counts. No blur or saveLayer.
