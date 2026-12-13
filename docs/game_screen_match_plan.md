# Game screen match plan (target screenshot)

Target image: `docs/reference/target_game_screen.png` (to be added by the owner).
The numbers below come from the task list; they are checked by eye against the
target on the emulator after each step.

## Differences: target vs current screen

| # | Area | Current | Target | Step |
|---|------|---------|--------|------|
| 1 | Screen background | sky gradient with three faint circles and a rounded square | one flat `#E9EDF3`, no shapes | A1 |
| 2 | Board backdrop | none; cells float on the sky | one big rounded panel `#DCE3EC`, radius 28, no border, no shadow, full width minus the side margin, all free height | A1 |
| 3 | Cells | flat `#C9D1DE`, radius 28% of cell, gap 16% | flat `#C9D2DE` for every drawn cell (locked dice too), radius 22%, gap 12% | A1 |
| 4 | Dice face | `#FFFBF0`, pips 8.2% radius | warm white `#FFFDF4`, pips 19% of die width (diameter), navy pips, red 1 | A2 |
| 5 | Locked dice | tan fill, dimmed pips | same fill as normal dice, white circle badge at the top-right with a dark lock | A2 |
| 6 | Clue tiles | navy-grey pending, green matched, red mismatch, red cross badge | red `#E0463A` pending, green `#1F9D5B` matched with a white check badge, grey hidden `?`; no cross badge, no navy pending | A2 |
| 7 | Top bar | home, restart, title, hearts chip then moves chip on the right | home, restart, centred title, one wide moves chip on the right | A3 |
| 8 | Moves chip | 46x44 pill | ~16% of screen width by 11% high, radius 20%, number over "MOVES" | A3 |
| 9 | Hearts | chip in the top row | own row under the top bar, left aligned, white pill with heart and count only | A3 |
| 10 | Tray | inset panel, dice centred, wraps | flat panel with the board panel colour and radius, edges equal to the board panel, dice space-evenly | A4 |
| 11 | Boosters | Clear Decoys hidden when the level has no decoys | all four always, locks with "Lv12" / "Lv16" badges and a toast | A4 |
| 12 | Banner | inset rounded card | full width, flush left/right/bottom, no radius | A4 |
| 13 | Gaps | mixed, board edge inset 4 | 16 dp between rows, 12 dp above the banner, 8 dp floor on short screens | A4 |

## Files to change

- `lib/core/theme/app_game_colors.dart` - background, panel, cell and dice tokens
- `lib/shared_widgets/backgrounds/flat_background.dart` - new, one flat fill
- `lib/shared_widgets/layout/game_scaffold.dart` - background slot
- `lib/shared_widgets/ads/banner_slot.dart` - flush banner (A4)
- `lib/features/game/presentation/widgets/board_panel.dart` - new, board slab
- `lib/features/game/presentation/pages/game_page.dart` - flat background, panel, tray and booster row
- `lib/features/game/presentation/painters/board_metrics.dart` - gap 12%, cell radius 22%, pip 19%
- `lib/features/game/presentation/painters/cell_painter.dart` - one fill per cell
- `lib/features/game/presentation/painters/die_painter.dart` - face, pips, lock badge
- `lib/features/game/presentation/painters/clue_style.dart`, `widgets/clue_tile*.dart` - two clue colours, no cross
- `lib/features/game/presentation/widgets/game_hud.dart` - moves chip, hearts row
- `lib/features/game/presentation/widgets/dice_tray.dart`, `booster_bar.dart` - panel look, four boosters
- `lib/features/game/application/booster_unlock_config.dart` - new, lock levels
- `test/game/*`, `test/pages/game_flow_test.dart`, goldens - look and layout checks

## Result on the device (levels 1, 5, 9, 24)

Side-by-side images: `docs/reference/compare_level1.png`, `compare_level5.png`,
`compare_level9.png`, `compare_level24.png` (target on the left).
Captured on `emulator-5554` at its normal size (1440x3120, 560 dpi).

What matches: flat `#E9EDF3` background, board panel, one cell fill, red and
green clue tiles with the check badge only, warm white dice with big navy pips,
locked dice with the corner lock badge, wide navy moves chip with infinity,
hearts pill on its own row, tray panel lined up with the board panel, four
boosters with Lv12 / Lv16 badges, flush banner.

Still different, and why:
1. The cells, dice and clue tiles are flat; the target has a very soft darker
   bottom edge. The task list allows "at most" that shade, so it is not added.
2. The hearts pill shows the mock value (3); the target shows the infinity
   sign. Unlimited hearts is already supported (`hearts: null`), the player
   mock still has a finite count.
3. The banner is the debug placeholder, not a real ad.
4. The board data is the generated level, so level 9 is not the target's 4x4
   sample board. Each level keeps its own layout.
5. The device screenshot keeps the Android status bar and gesture bar.
