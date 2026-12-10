# DiceDoku game visuals — file plan

Game-specific art only: dice, board cells, clue tiles, tray, board layout and
their animations. All driven by mock view models. No rules, no level
generation, no drag-and-drop. Every colour, radius, size ratio and duration
comes from a token (`lib/core/theme`) or from `board_metrics.dart`; nothing is
drawn from an image asset.

## Tokens

| File | Purpose |
|---|---|
| `lib/core/theme/app_game_colors.dart` | `GameColors` (die cream/pip/decoy/ghost, cell greys, clue pending/hidden, badges, tray) + `GameGradients` built from them |

## View models (`lib/features/game/presentation/models`)

| File | Contents |
|---|---|
| `die_visual.dart` | `DieKind {normal, locked, decoy, ghost}`, `DieVisual(value, kind)` |
| `clue_visual.dart` | `ClueSide {top, bottom, left, right}`, `ClueState {pending, matched, mismatch, hidden}`, `ClueVisual(side, lineIndex, target, current, state)` |
| `board_visual.dart` | `BoardCellVisual(row, col, die, isHole, isHighlighted, isHint)`, `BoardVisual(rows, cols, cells, clues)` |
| `tray_visual.dart` | `TraySlotVisual(value, count)`, `TrayVisual(slots)` |
| `mock_boards.dart` | `MockBoards.simple4x4()`, `.staggered()`, `.locked()`, `.hiddenDecoys()`, `.uniform(rows, cols)` (tests only) |

## Metrics

| File | Purpose |
|---|---|
| `lib/features/game/presentation/painters/board_metrics.dart` | Every ratio used by painters and layout: cell gap, radii, pip size/spread, lip, clue numbers, badge, shake, scale limits |

## Painters (`lib/features/game/presentation/painters`)

| File | Purpose |
|---|---|
| `die_painter.dart` | `DiePips.positions(value)` + `DiePainter` — cream face, lip, gloss, pips (1 is red), pip shading, locked/decoy/ghost variants, dragging lift |
| `cell_painter.dart` | `CellVisualState` + `CellPainter` — inset grey cell, inner shadow, bottom highlight, green/red/hint glow |
| `clue_style.dart` | `ClueStyle` per `ClueState` (face gradient, lip, badge) + `lerpClueStyle` |
| `dice_fx_painter.dart` | Poof particles, sparkle ring, lock/decoy badge glyphs |

## Widgets (`lib/features/game/presentation/widgets`)

| File | Purpose |
|---|---|
| `dice_widget.dart` | `DiceWidget(value, size, kind, dragging, triggers)` + lock badge, decoy marker |
| `dice_animations.dart` | `DiceLandAnimation`, `DiceShake`, `DicePoof`, `DiceWiggle`, `DiceAnimationController` |
| `board_cell.dart` | `BoardCell` — states, hint pulse, hover, semantics |
| `clue_tile.dart` (+ `clue_tile_parts.dart`) | `ClueTile` (all four states), numbers and the hidden shimmer face |
| `animated_clue_tile.dart` | `AnimatedClueTile`: colour cross-fade, number tween, check pop, sparkle ring, hidden flip |
| `cell_drop_target.dart` | Marked extension point; forwards its child for now |
| `board_view.dart` (+ `board_view_parts.dart`) | `BoardView` — LayoutBuilder sizing, gutter ring, staggered positions, `GamePanel` backdrop, per-cell keys |
| `dice_tray.dart` | `DiceTray` + `TraySlot` (ghost slot, count badge, selected lift) |
| `dice_floating_ghost.dart` | Drag ghost: lifted, tilted die |
| `booster_bar.dart` | Four `BoosterButton`s |
| `game_hud.dart` | `GameTopBar` with home/restart, level title, MOVES pill, optional hearts |

## Gallery & preview (`lib/features`)

| File | Purpose |
|---|---|
| `dev_gallery/sections/game_visuals_section.dart` | Dice faces × kinds × sizes, clue state cycler, reveal flip, link to the preview |
| `dev_gallery/preview/game_preview_screen.dart` | `/dev/game-preview`: HUD + board + tray + boosters, board dropdown, device size toggle, text scale |
| `dev_gallery/preview/demo_board_controller.dart` | Throwaway demo state: select a tray slot, tap a cell, place the die, recompute clue sums |
| `core/routing/app_router.dart` | New debug route |

## Shared kit changes (reuse, not copies)

| File | Change |
|---|---|
| `shared_widgets/buttons/chunky_face.dart` | New: the one lip + glossy face implementation, used by `GameButton` and `ClueTile` |
| `shared_widgets/buttons/game_button_parts.dart` | `_ButtonFace` now uses `ChunkyFace` |
| `shared_widgets/indicators/count_badge.dart` | Optional dark tone for tray counts |
| `shared_widgets/layout/game_top_bar.dart` | Title scales with `FittedBox` instead of ellipsizing |
| `shared_widgets/layout/game_scaffold.dart`, `panels/game_panel.dart` | Set the game `DefaultTextStyle` (without it, `Text` outside a `Material` gets Material's yellow error underline) |
| `assets/icons/restart.svg`, `undo.svg` | Added the missing `viewBox`; they were drawn off-canvas and rendered blank |

## As built — deviations

- Clue tile is split over three files (`clue_tile.dart`, `clue_tile_parts.dart`,
  `animated_clue_tile.dart`) to stay under the line limit.
- Lock and decoy badges are painted in code, not `AppIcon`: at 18–22 px an
  asset would land on the PNG cap and flicker while loading. `AppIcon` is still
  used for the HUD, boosters and tray-adjacent surfaces.
- `GameSwitch`-style press animation is not used on cells or clue tiles: they
  are not buttons. The chunky lip/gloss look is shared through `ChunkyFace`.
- Hidden clue tiles shimmer forever, so the tests pump fixed frames instead of
  `pumpAndSettle`.
- `CellDropTarget` is a pure pass-through until the drag layer exists.
- Existing kit goldens were regenerated once, because the `DefaultTextStyle`
  fix removed a yellow error underline that they had captured.


## Tests (`test/game`)

| File | Covers |
|---|---|
| `game_test_helpers.dart` | Pump helpers, fixed surfaces, golden key |
| `die_pips_test.dart` | Pip positions for 1..6 are unique and inside 0.1–0.9 |
| `board_layout_test.dart` | 3×3 and 7×7 at 360×640, text scale 1.0 and 1.3: no overflow, square cells, gutters |
| `clue_tile_test.dart` | Semantics text per state, matched pop completes, controller disposed |
| `dice_tray_test.dart` | Count 0 shows a ghost die and no badge |
| `golden_game_test.dart` | Dice faces, dice kinds, clue states, four mock boards at 360×640, tray with ghost |

## Verify

`flutter pub get`, `flutter analyze`, `flutter test`, then a profile run of
`/dev/game-preview` with rapid placement to report fps.
