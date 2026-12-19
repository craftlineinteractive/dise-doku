# 13 — Empty cell shadow and die fit

## 1. What I reported (shortened)

Look at the well painter. I see the left and right inner shadows thin and equal, the top shadow bigger, all the same color and hardness, and I want a visible gap around a die on all four sides. Report exact numbers in code today (thickness ratios, opacity, gradients, highlight strips, ring ratio around the die, lip), produce zoomed crops (golden or screenshot at same pixel scale) of an empty cell and a cell with a die, and measure die-to-cell gap in pixels on each side (should be equal; note asymmetry from lip/thickness). Say what is wrong compared with my wish (three equal-looking shadow sides? reference `docs/reference/ref_board_wells.png`) and list parameters to change.

## 2. Current behavior

- **BoardMetrics** (`lib/features/game/presentation/painters/board_metrics.dart`):
  - `cellRadiusRatio = 0.22` (line 22); `dieRadiusRatio = cellRadiusRatio`, so die and cell share one radius.
  - `wellShadowRatio = 0.07` (line 29) — top **and** left inner shadow thickness, share of cell.
  - `wellHighlightRatio = 0.025` (line 32) — bottom **and** right inner highlight thickness.
  - `dieRimRatio = 0.035` (line 35) — even ring of well floor around a resting die per side; `dieInCell(cellSize) = cellSize * (1 - 0.035*2) = 0.93 * cell` (lines 38–39).
  - `maxCellSize = 64`, `minCellSize = 36` (lines 14–18).
- **CellPainter** (`cell_painter.dart:63-145`):
  - Floor rounded rect radius `cellRadius(s)` (`s * 0.22`, min `AppRadii.cell`).
  - Shadow strips: top rect `s × 0.07s`, gradient from `wellShadow @ alpha 0.28` to transparent; left rect `0.07s × s`, same gradient from left to right. Both overlap at the top-left corner (darker corner).
  - Highlight strips: bottom `s × 0.025s` and right `0.025s × s`, gradient from `wellHighlight @ alpha 0.55` to transparent.
  - No shadow on right/bottom; no highlight on top/left. Strips are inside a rounded-rect clip.
- **DiePainter** (`die_painter.dart:88-125`):
  - `s = die size`; lip = `s * DieLift.lipRatio(lift)` where resting `lipRestRatio = 0.035` (`die_lift.dart:13, 42`), lifting adds 0.055 up to 0.09.
  - `faceSide = s - lip`; `radius = BoardMetrics.dieRadius(faceSide)`.
  - Lip drawn as rounded rect `(left, top+lip, faceSide, faceSide)` in lip color; face drawn at `(left, top, faceSide, faceSide)`; pips inside face. Face and lip together fill the die box, so box stays centered.
- **Resting numbers at 64 dp cell (max; at 36 dp cell scale proportionally)**:
  - Die box = 0.93 × 64 = **59.52 dp**; geometric gap on each side = 64 × 0.035 = **2.24 dp** (at 36 dp: box 33.48, gap 1.26 dp; at 44 dp: box 40.92, gap 1.54 dp).
  - Lip thickness = 59.52 × 0.035 = **2.08 dp** (3.26% of cell); face side = 57.44 dp. Face is flush with top of die box; lip fills the bottom 2.08 dp of the die box.
  - Top/left shadow thickness = 64 × 0.07 = **4.48 dp** (alpha 0.28 at rim fading over 4.48 dp); bottom/right highlight thickness = 64 × 0.025 = **1.60 dp** (alpha 0.55). Top/left shadow is **2.8× thicker** than bottom/right highlight, alpha differences 0.28 vs 0.55; top and left are equal to each other, bottom and right are equal to each other.
  - Pyramidal asymmetry: top floor gap is 2.24 dp from die box, but top **shadow strip** reaches 4.48 dp inward, so it extends past the 2.24 dp gap and reaches under/behind the die top edge (2.24 dp of shadow hidden under die, 2.24 dp visible? At cell top 0..4.48 strip; die starts at 2.24, so the lower 2.24 dp of strip is under die). Left same. Bottom highlight 1.60 dp lies entirely within the 2.24 dp gap; bottom face gap is visually 2.24 dp floor + 2.08 dp beige lip = face sits 4.32 dp from bottom cell edge? Re-evaluate: die box bottom at 64−2.24=61.76; face bottom = die top + faceSide = 2.24+57.44=59.68; lip runs 4.32..61.76. So floor gap below die box = 2.24; face is 4.32 dp above bottom cell edge, with beige lip occupying 2.08 dp of that. Top face is 2.24 dp below cell top. So visual face-to-cell gaps: top 2.24 dp, left 2.24, right 2.24, bottom **4.32 dp** (of which 2.08 is beige lip, 2.24 floor). If treating the die body including lip, gap is 2.24 all sides, but the face appears shifted up and bottom looks thicker/beige while top looks darker.
- Reference images: `docs/reference/ref_board_wells.png` (copied `screens/wells_reference.png`), `docs/reference/compare_wells.png` (`screens/wells_compare_reference.png`). Plan doc `docs/die_lift_and_wells_plan.md`.

## 3. Root cause

`cell_painter.dart:79-134` paints the inner shadow only on top and left with 7% thickness and alpha 0.28 (gradient to transparent) and a highlight only on bottom and right with 2.5% thickness and alpha 0.55. This creates a strong directional bevel, not equal-looking recessed shadow on all four sides. `BoardMetrics.dieRimRatio = 0.035` creates equal geometric gaps, but `DiePainter`/`DieLift.lipRestRatio = 0.035` adds a beige side lip inside the die box, shifting the face up and making the bottom gap look different. Die box and cell share `cellRadiusRatio = 0.22`; at small cells the radius and thin rim reduce the visible gap.

## 4. Evidence

- Level: **MEASURED** from code constants + arithmetic; reference images copied. **No new zoomed crops were generated in this audit**, and no pixel measurement of a rendered cell was performed (I cannot view images). Existing `docs/reference/compare_wells.png` and `ref_board_wells.png` show the previous comparison.
- Log / files: `lib/features/game/presentation/painters/{board_metrics,cell_painter,die_painter,die_lift}.dart`; `docs/die_lift_and_wells_plan.md`.
- Numbers table above (cell 64/44/36 dp).

### What is wrong vs the wish

| Wish | Current |
|---|---|
| Visible gap around die on all four sides | Geometric rim 3.5% per side (2.24 dp at 64 dp, only 1.26–1.54 dp on small boards) — thin; lip makes bottom face gap 4.32 dp vs top 2.24 dp |
| Equal-looking shadow sides | Top and left are thick 7% shadow; bottom and right are thin 2.5% highlight; no shadow on bottom/right |
| Same color/hardness? | Top/left navy-grey shadow alpha 0.28 (4.48 dp), bottom/right white highlight alpha 0.55 (1.6 dp) — opposite light direction, not equal recess |
| Reference image match | Reference has a deeper even inner rim; current is asymmetric directional bevel |

## 5. What the fix would need

- Chosen look: either an even inner shadow ring around all four sides (same thickness/alpha/gradient direction per side) or a consistent light-from-top-left bevel with larger visible gap; compare against `ref_board_wells.png`.
- Adjust `BoardMetrics` parameters: `wellShadowRatio` (7%) / `wellHighlightRatio` (2.5%), alphas 0.28/0.55, `dieRimRatio` (3.5%), `cellRadiusRatio`/`dieRadiusRatio` (0.22), `minCellSize` (36) if tiny gaps are too small.
- Update `CellPainter` draws: add bottom/right shadow or unify ring; decide gradient vs flat hardness; keep one cached `Picture` per size/floor colour (cache key includes dpr).
- Update `DiePainter`/`DieLift.lipRestRatio` to reduce/center lip asymmetry: either center face vertically (top/bottom lip split) or reduce rest lip, so face gap looks equal all sides; verify lift/drag still reads.
- Produce zoomed crops at consistent pixel scale (widget golden at dpr 1 and 2, crop one empty cell and one cell with a resting die) and measure gaps in pixels per side; update `docs/die_lift_and_wells_plan.md` and goldens (many board goldens).
- Check small-cell density (5×5 at 360×640 = 44 dp cell from progress.md; 36 dp min) so gap does not disappear.

## 6. Rules and validations

- A resting die in any cell has an equal visible gap on all four sides at 36/44/64 dp cell sizes (within 0.5 px at chosen reference scale), and the die stays centered in the cell.
- Empty well shadow/highlight looks consistent on all four sides per the chosen reference; no clipping outside rounded cell.
- Die lip/lift: resting state still shows side thickness; dragging/lifted state still scales/rises/shadow per `DieLift` and does not clip cell.
- Cache still reuses `Picture` per size/floor/dpr; no per-frame allocations added.
- Existing board/cell/die golden tests updated only for intended visual changes; hit testing/geometry unchanged (`BoardGeometry` cell positions/sizes).

## 7. Tests to add

- Golden crops (empty cell + resting die) at 36 dp, 44 dp, 64 dp cells and dpr 1/2.
- Parameter/geometry test: die rect inset from cell equals `dieRimRatio * cell` on every side; face/lip offset documented.
- Cache test update if key/paint changed; widget test that 5×5 board at 360×640 still fits and cells ≥ min size.
- Lift/drag animation snapshots (if any existing die lift tests cover, extend).

## 8. Risks and side effects

- `CellPainter` cache key/`CellWellSprites` and many board goldens (`test/ui`, `test/pages`, `test/game`) will change; golden update noise is large.
- Increasing shadow thickness can make the board look dirty or reduce clue contrast; changing `dieRimRatio` shrinks dice/pip legibility on small cells.
- Changing die radius affects pips and Decoy/Hint badges; `DiePainter` lip geometry is shared with dragged/lifted die.
- `CellWellSprites` naming in code (`wellShadowRatio`) used in tests; update tests.

## 9. Open questions

- Light direction: keep top-left light with an even visible ring, or make all four sides an equal inner shadow (no highlight)? Recommendation: even inner shadow ring plus a subtle bottom-right highlight, with a slightly larger rim (~4.5–5%).
- Bottom lip: keep lip (gives 3D dice) and center it vertically, or reduce resting lip so die looks flat? Recommendation: keep a small lip but center face so top/bottom gaps look equal.
- Target reference: `docs/reference/ref_board_wells.png` or `compare_wells.png`? Confirm which is the final look.
