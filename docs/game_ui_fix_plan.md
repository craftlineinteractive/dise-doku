# Game screen UI fix pass — plan and findings

Scope: UI only, on the game screen. No rule, engine, solver or level data change.

## 1. What I saw on the device

Emulator `emulator-5554`, density 240 (360x640 dp), build at `8b2f3e0` plus the
uncommitted icon and tray-count work.

Screenshots: `/tmp/step0_l1_360.png`, `/tmp/step0_l5_360.png`,
`/tmp/step0_l13_360.png`, `/tmp/step0_l7_360.png`, `/tmp/step0_l7_430.png`.

### Board

1. **Cells look puffy, not flat.** Every cell is grey with a blurred shadow
   inside all four edges and a darker top strip, so it reads as a soft 3D
   pillow. The style guide says flat.
2. **The die is much smaller than its cell.** The die takes 82% of the cell,
   so a 4x4 board shows dice floating in large grey boxes with a visible ring
   of cell around every die.
3. **Cells and dice have different corner radii**, which shows on the corners
   even when the die nearly fills the cell.
4. **Small boards are not centered.** On level 5 the 3x4 grid sits left of
   centre: the left clue column starts at x=145 and the right clue column ends
   at x=673 of 864, so the whole board is shifted left and the space below
   the board is empty.
5. **A clue can sit far from the line it describes.** The top row clues are
   drawn a full cell above their column, and the left clues for one-cell rows
   read as if they belong to the neighbouring row.
6. **No visual link between a clue and its line.** The only cue is position.

### Clue tiles

7. **Every unmatched clue is red.** A level with three unmatched lines shows
   three red tiles, which looks like three errors. Red is also the feedback
   colour for "over target", so the two meanings collide.
8. **Green only means "matched".** It carries no information about which row
   or column the tile belongs to.
9. **Missing status cues.** A matched tile has a check badge, but an over
   target tile has only a small cross; there is no pop on the line and no
   calm/over distinction beyond the badge.
10. **Hidden clues** are grey with a "?" and no link to their line colour.

### Top bar

11. **The moves pill changes width.** "∞ MOVES" and "24 MOVES" are different
    widths, so the chips move when the level changes.
12. **The moves number and caption are in one row**, so the pill is wide and
    the number is not optically centred.
13. **The title is not visually centred** between two 44 dp buttons and two
    chips of different width.
14. **The hearts chip shows the heart and "3"** (good), but the chip width
    changes when the count goes from 1 to 2 digits.

### Bottom stack

15. **The gap between the board and the tray is huge** on a small board and
    tiny on a big one; it is whatever the `Expanded` body leaves over.
16. **Tray dice are small** (38 dp slot, 48 dp target not met) and the count
    badge sits on the die corner, half cut by the panel edge.
17. **Boosters show "Clear" on levels with no decoys** (level 5 has none), so
    a dead booster takes a slot.
18. **The banner sits close under the boosters** with no reserved gap.
19. **Tray selection** uses a scale plus a shadow, with no flat accent fill.

### Tutorial

20. On level 1 the tutorial overlay covers the board, so the first board a
    player sees is dimmed. (Out of scope for this pass except that the layout
    behind it must still be correct.)

## 2. Plan

### Step 1 — board draws only real cells

- `BoardVisual` skips holes; a cell that no clue touches is not drawn either.
- `CellPainter` becomes one flat rounded fill (no shadow, no gradient, no
  border). State tints stay, applied to the fill only.
- Keep the even gap; the gap ratio already derives from the cell size.

### Step 2 — per-line colours

- `lib/core/theme/line_color_palette.dart`: six hues (blue, orange, purple,
  teal, pink, amber), each with a strong tone and a soft tint, no red, no
  green. White or navy text picked per hue for AA contrast.
- `LineColorAssignment`: deterministic per level. Rows take palette entries
  0,1,2…; columns take entries offset by half the palette, so a row colour
  and a column colour never clash on a shared cell. Cycling when a level has
  more lines than colours, with an offset that keeps neighbours apart.
- Clue tile fill = strong tone of its line. Cell fill = row tint; a small
  rounded bar along the top edge carries the column colour.
- Status: matched = white check badge, pop, and a brief bright pulse of the
  line's cells; over target = "x" badge plus a shake; under target calm.
  Hidden = grey tile with "?" and a dot of its line colour.
- Deuteranopia check with a simulated screenshot.

### Step 3 — sizing

- `lib/features/game/presentation/painters/board_sizing.dart`:
  `cellFor(available, rows, cols)` = `clamp(available / max(rows, cols),
  minCell, maxCell)` with `minCell = 36`, `maxCell = 64`, then
  `snap(value, dpr)`.
- One snapped cell size drives cells, clues, dice and gaps.
- Die: same size, radius and origin as the cell. Remove `dieInsetRatio`.
- Clue tiles align on the same snapped grid.

### Step 4 — top bar

- Left: Home, Restart. Centre: title (scaled down if needed). Right: hearts
  chip and moves chip, both fixed size.
- Hearts chip: heart + remaining count only, fixed width, pop on change.
- Moves chip: navy pill, number above, "MOVES" below, tabular digits, count
  tween, amber at 3 or fewer, red at 0, code-drawn infinity for null.
- `Semantics` on both chips; delete `_MovesPill`.

### Step 5 — bottom stack

- `GameSpacing` bottom gaps: 16 board→tray, 16 tray→boosters, 12 boosters→
  banner, 8 minimum.
- Board shrinks first, then the gaps compress to 8, never 0.
- Tray dice 48 dp, even gap, accent fill for the selected slot.
- Hide Clear when the level has no decoy and re-centre the row.

### Step 6 — tests

- Layout tests for 3x3, 3x4, 4x4, 5x5 at 360x640, 390x844, 430x932, text 1.3.
- Sizing clamp plus snapping unit tests.
- Die rect equals cell rect (widget test on painted rects).
- HUD chip tests (heart number only, infinity, fixed size, colours).
- `LineColorAssignment` unit tests.
- Goldens for levels 1, 5, 4x4, the top bar states, a coloured cell and clue
  states; look at each before accepting.

### Step 7 — device verification

- Screenshots of levels 1, 2, 5, 13, a 4x4 and a 5x5 at 360x640 and 430x932,
  plus a zoomed crop of a die on a cell.

## Step 2 was reverted

The per-line colours from step 2 are gone, at the owner's request: cells are
plain grey, clue tiles use the earlier navy/green/red look, and the palette,
the assignment and their test are deleted. The rest of the pass stays.
