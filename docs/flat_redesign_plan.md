# DiceDoku — flat redesign plan

Goal: SIMPLE, FLAT, 2D, GAME-LIKE. No 3D lips, no gloss, no borders on
components, no diamonds/ribbons, one soft shadow for dialogs and the lifted
die. Still a game: big rounded corners, Lilita One, saturated flat colour,
bouncy press.

This file lists every change. It is updated as each step lands.

## Rule summary (applies to every file below)

- Solid fills only. The sky keeps one soft gradient.
- No `Border`, `BorderSide`, stroked rects, thick text strokes.
- State = fill colour, opacity, scale or a small badge — never an outline ring.
- One shadow token: `AppShadows.overlay` (dialogs, sheets, dragged die).
- Titles are plain bold text. No ribbon, no diamond, no rhombus.

## Step 1 — remove the level map

Delete:

- `lib/features/levels/presentation/pages/levels_page.dart`
- `lib/features/levels/presentation/widgets/level_map_view.dart`
- `lib/features/levels/presentation/widgets/level_node_button.dart`
- `lib/features/levels/presentation/painters/level_path_painter.dart`
- `lib/features/levels/data/mock/levels_mock.dart`
- `test/pages/levels_test.dart`
- `test/pages/goldens/levels.png`

Change:

- `lib/core/routing/app_routes.dart` — drop `levelsPath` / `levels`.
- `lib/core/routing/app_navigation.dart` — drop `goLevels()`.
- `lib/core/routing/app_router.dart` — drop the `/levels` route.
- `lib/features/home/data/mock/player_mock.dart` — add `currentLevelProvider`.
- `lib/features/home/presentation/pages/home_page.dart` — no Levels button.
- `test/pages/navigation_test.dart`, `layout_test.dart`, `goldens_test.dart` —
  no level-map cases.
- `task_plan.md`, `progress.md`, `docs/pages_plan.md` — record the removal.

## Step 2 — flat tokens and shared kit

Change:

- `lib/core/theme/app_colors.dart` — no lip colours, no gloss colours; flat
  palette plus one `shadowSoft`.
- `lib/core/theme/app_gradients.dart` — keep `sky` only.
- `lib/core/theme/app_shadows.dart` — keep `overlay` only.
- `lib/core/theme/app_game_colors.dart` — flat art colours, no gradient class.
- `lib/shared_widgets/typography/outlined_text.dart` — plain text, no stroke.
- `lib/shared_widgets/buttons/game_button.dart`, `game_button_parts.dart` —
  solid fill, scale 0.95 + darken on press.
- `lib/shared_widgets/buttons/icon_game_button.dart`,
  `booster_button.dart`, `pressable.dart` — same press model, no lip.
- `lib/shared_widgets/panels/game_panel.dart` — flat light/dark/inset.
- `lib/shared_widgets/dialogs/game_dialog.dart` — flat panel, bold title,
  plain dim barrier (no blur), pop-in kept.
- `lib/shared_widgets/layout/page_header.dart` — back + bold title.
- Indicators/controls/toast/loader — flat versions.
- Delete `lib/shared_widgets/buttons/chunky_face.dart`,
  `lib/shared_widgets/panels/ribbon_header.dart`.
- Dev gallery sections updated; `panels_section.dart` loses ribbon demos.

Delete/rewrite tests: `test/ui/game_button_test.dart`,
`test/ui/booster_button_test.dart`, `test/ui/game_dialog_test.dart`,
`test/ui/game_switch_test.dart`, `test/ui/coin_indicator_test.dart`,
`test/ui/golden_kit_test.dart` (+ goldens) expect the old look.

## Step 3 — flat game visuals

Change:

- `lib/features/game/presentation/painters/die_painter.dart` — flat die, flat
  pips, no edge/lip/gloss.
- `painters/cell_painter.dart` — flat cell, fill-tint states, no ring.
- `painters/clue_style.dart` — flat fills per state.
- `painters/dice_fx_painter.dart` — flat badges, filled sparkle dots.
- `painters/board_metrics.dart` — drop lip/gloss ratios, add badge ratios.
- `widgets/clue_tile.dart`, `clue_tile_parts.dart` — flat tile, no ChunkyFace.
- `widgets/board_view.dart` — flat board panel.
- `widgets/dice_tray.dart` — flat slots, flat selected fill.
- `widgets/game_hud.dart` — flat navy pill.
- `widgets/board_cell.dart` — unchanged API, new painter states.

## Step 4 — page cleanup

Change:

- `lib/features/home/presentation/pages/home_page.dart` — no version text,
  three actions, flat logo with 3 bobbing dice.
- `lib/features/settings/presentation/pages/settings_page.dart` — flat rows,
  version label kept above the banner slot.
- `lib/features/shop/presentation/pages/shop_page.dart`,
  `widgets/shop_item_card.dart`, `widgets/product_art.dart` — flat.
- `lib/features/rewards/**` — flat cells and dialog.
- `lib/features/splash/presentation/pages/splash_page.dart`,
  `widgets/game_logo.dart` — flat logo, dice drop, plain title.
- `lib/features/game/presentation/dialogs/win_dialog.dart`,
  `lose_dialog.dart` — lower density, fits 360x640.
- `lib/features/game/presentation/widgets/booster_bar.dart` — smaller tiles.
- `lib/shared_widgets/backgrounds/game_background.dart` — static gradient,
  few flat shapes, `RepaintBoundary`. `bokeh_painter.dart` deleted.
- `lib/shared_widgets/layout/game_top_bar.dart` — plain title.

## Step 5 — banner ad slot

Add:

- `lib/shared_widgets/ads/banner_slot.dart` — reserved slot, height provider,
  `bannerAdsEnabledProvider`, debug placeholder, AdMob hook comment.

Change:

- `lib/shared_widgets/layout/game_scaffold.dart` — `showBanner` (default true).
- Every page uses the scaffold default; splash passes `showBanner: false`.
- Tests: `test/pages/banner_slot_test.dart`.

## Step 6 — performance pass

- Remove `BackdropFilter` (dialog + sheet), the animated background, big-tree
  `Opacity`, tinted gradients on components.
- Measure before/after in profile mode, 64-frame windows → `docs/perf.md`.

## Step 7 — tests and verification

- Goldens regenerated (home, shop, settings, win, lose, daily reward; levels
  deleted) and reviewed as PNGs.
- New tests: banner slot, no overflow with the slot, no `/levels` route, home
  has no Levels button and no version text.
- Full-page layout matrix at 360x640, 390x844, 430x932, 1.3x text.
- Device screenshots of every page and both result dialogs.
