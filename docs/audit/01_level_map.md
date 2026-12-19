# 01 — Level map: one simple forest theme

## 1. What I reported (shortened)

I want ONE simple forest-theme map and everything else removed. Use the same theme for all sections. List every file, painter, theme, decor kind, gate, banner, lucky spot, animation and test that belongs to the 100 section themes and decorations. Say which parts a simple forest map needs (road, nodes, stars, avatar), what can be deleted, what walk and section unlock depend on. Include profile fields `luckySpotsFound` and `mapSeenLevel`. Say if Lucky Spots should stay (feature, not theme) and mark it as a question.

## 2. Current behavior

- **Theme data**: `lib/features/map/domain/section_theme.dart`.
  - `DecorKind` has 31 values (lines 7–38): tree, flower, hill, cloud, wave, palm, shell, boat, pine, mushroom, log, snowCap, snowman, flake, cactus, dune, sun, blossomTree, petal, lantern, rainbowArc, star, crystal, rock, glowDot, leafTree, pumpkin, leaf, moon, stalactite (plus base).
  - `GateStyle` has 10 values (line 40): wooden, rope, log, ice, stone, torii, white, crystal, autumn, night.
  - `kBaseThemes` has 10 base themes (lines 79–284): sunnyMeadow, sandyShore, pineForest, snowyPeaks, desertDunes, cherryGarden, cloudKingdom, crystalCaves, autumnHills, nightSky.
  - `themeFor(section)` (lines 447–515) picks `baseIndex = (section-1) % 10` and `variant = (section-1) ~/ 10`, rotates hue by `36 * variant`, flips lightness, computes `decorCount` and `variantSeed`. So section 3, 13, …, 93 use pineForest with different shifts; other sections use other themes.
  - `pineForest` is base index 2 (`section_theme.dart:115-134`): decor pine/mushroom/log/hill/flower, gateStyle log.
- **Painters and widgets**:
  - `map_background_painter.dart` draws base gradient/sky and calls decor painters by `DecorKind`.
  - `map_glyphs.dart` holds code-drawn decor glyphs for all `DecorKind`s.
  - `section_gate.dart` draws `GateStyle`-specific gates; `section_banner.dart` draws the section banner from the `SectionTheme`.
  - `map_chunk.dart` builds one 10-level chunk with background, path, nodes, lucky spots and gate/banner.
  - `map_node.dart`, `map_node_state.dart`, `path_geometry.dart`, `map_path_painter.dart`, `map_avatar.dart`, `lucky_spot_widget.dart`, `go_to_current_button.dart`, `level_start_sheet.dart`.
  - `level_map_page.dart` (707 lines) builds the scroll view, per-section chunks (`themeFor(section)` at lines 415, 558, 604), unlock animation (`_unlock` lines 65–103, 299–326), avatar walk (`_buildAvatar`, lines 631–670), confetti (line 591), banner (line 602), lucky spots (line 497).
- **Lucky Spots**: `lucky_spots.dart` defines `LuckySpot` (line 5) and `LuckySpots.spotsForSection` (line 40), 3 per section, deterministic, reward 30 coins (60 every 10th section). `MapController.collectLuckySpot` (`map_controller.dart:296-316`) grants coins through `EconomyService.applyGrant` and adds the id to `profile.luckySpotsFound`. UI in `map_lucky_collected_reference.png`.
- **Walk and unlock**: `MapConfig.hopDurationMs = 320`, `hopHeight = 14` (`map_config.dart:67-69`). `WalkTimeline` in `map_controller.dart:125-190`; `requestWalkForProfile`, `finishWalk`, `finishUnlock`, `_unlockSectionFor` at lines 215–290. Arrival saves `profile.mapSeenLevel` and flushes. Section unlock fires `unlockCelebration()` (jingle + success haptic) at lines 324–327 and plays the `_unlock` controller (gate slide, banner in/hold/out) plus confetti. `_reduceMotion` skips animations (`level_map_page.dart:108-111, 219, 237, 409-415, 567, 592, 663`).
- **Profile fields**: `PlayerProfile.luckySpotsFound` (`player_profile.dart:111`) and `mapSeenLevel` (line 114), JSON keys `luckySpots` and `mapSeenLevel` (lines 275–276), defaults at 416–417; migration sets `mapSeenLevel` for existing players (`profile_migrations.dart:94-107`).
- **MapLab**: `lib/features/dev_gallery/map_lab_page.dart` (`/dev/map-lab`) shows 100 theme thumbnails and toggles (`map_providers.dart`). Tests: `test/map/map_lab_test.dart`, `map_lab_toggles_test.dart`.
- **Docs and tests**: `docs/level_map_plan.md`, `docs/map_themes.md`, `docs/map_performance.md`; `test/map/` has 19 test files + 18 goldens (`theme_001.png` …); reference screenshots `docs/reference/map_*.png`.

## 3. Root cause

`section_theme.dart:447-515` maps every section number to one of 10 base themes plus a hue/decor variant. Every consumer (`map_chunk.dart`, `level_map_page.dart:415,558,604`, `MapLab`) takes a theme by section, so 100 themed sections and all 31 decor kinds/10 gate styles are reachable. There is no single-theme constant or removal path today.

## 4. Evidence

- Level: **CODE-ONLY** for rendering; **MEASURED** for list counts from source.
- Commands: source reads and grep; no map code changed.
- Numbers: 10 base themes, 10 `GateStyle`s, 31 `DecorKind`s, `themeFor` cycles mod 10; 19 map tests, 18 goldens.
- Screenshots: `screens/map_home_reference.png`, `screens/map_section_banner_reference.png`, `screens/map_lucky_collected_reference.png`, `screens/game_11_chips_reference.png` (section features not map theme).
- Limits: I did not view animation or run the map page visually; no new map screenshots were generated.

## 5. What the fix would need

- Chosen forest theme: keep only `pineForest` colors, decor (pine, mushroom, log, hill, flower) and `GateStyle.log`; make section-independent theme constants (no variant hue/lightness shift, fixed decor count/seed rule).
- Delete 9 other base themes, hue variant logic and `variantSeed`-driven shifts; simplify `DecorKind`/`Glyph` painter to the forest set (or remove unused glyph branches).
- Update `map_chunk.dart` and `level_map_page.dart` to use one forest theme for all sections; keep road (`path_geometry`, `map_path_painter`), nodes/stars (`map_node`, `map_node_state`), avatar (`map_avatar`, `WalkTimeline`), chunk layout.
- Keep walk and section-unlock moment; simplify only theme-specific gate/banner art if needed. Keep reduce-motion behavior until issue 20 decides the system flag.
- Decide Lucky Spots (feature, not theme): if kept, keep `lucky_spots.dart`, widget, `collectLuckySpot`, `luckySpotsFound`; if coins are removed (#5), replace its 30/60-coin reward (see conflicts).
- Remove MapLab theme gallery or reduce it to the forest theme; remove 100-theme tests/goldens/docs.
- Update `docs/map_themes.md`, `docs/level_map_plan.md`, `docs/map_performance.md` and map goldens.

## 6. Rules and validations

- Every section 1–100 renders identical forest colors/decor/gate/banner structure.
- Road geometry, level order, node states (locked/current/completed with stars), avatar position and walk hop timing stay correct for levels 1–10000.
- Unlock still triggers exactly when arriving at the first level of a new section; `mapSeenLevel` and `luckySpotsFound` round-trip in saves.
- No reference to deleted themes/decor/gate styles remains in lib, tests or docs; MapLab route still opens.
- Reduce-motion still skips walk/pulse/unlock animation.

## 7. Tests to add

- All sections use the forest theme (colors, gate style, decor list) and no section varies hue/decor.
- Golden for level 1, level 100, section boundary/banner at one size (and small 360x640).
- Map still builds for 100 sections; no deleted `DecorKind`/`GateStyle` compile references.
- Profile migration test: existing `mapSeenLevel`/`luckySpotsFound` remain readable.
- Reduce-motion still produces no animation.

## 8. Risks and side effects

- `section_palette_contrast_test.dart` and `section_theme_test.dart` assume 10 themes/variants; they must be rewritten.
- Existing saves with `luckySpotsFound` ids from other themes: ids are per section/spot index, so ids remain meaningful if spots stay; if Lucky Spots are removed, leave fields inert or migrate.
- Deleting decor kinds can break `map_glyphs.dart` switch exhaustiveness and golden files.

## 9. Open questions

- Should Lucky Spots stay? Recommendation: keep as a map feature; if coins are removed, make them grant a booster or heart instead.
- Should the section-unlock banner keep confetti/jingle, or only the gate opening?
- Does "one forest theme" allow the 3-decor variety inside a section, or one fixed decor set everywhere?
