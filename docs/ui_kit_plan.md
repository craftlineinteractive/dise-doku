# DiceDoku UI kit — file plan

Design system + shared widgets only. No game logic, no real screens (the dev
gallery is the only screen). Every visual value comes from `lib/core/theme`.

## Tokens & feedback

| File | Purpose |
|---|---|
| `lib/core/theme/app_colors.dart` | Palette: navy, sky, green/red/blue/gold + lips + light variants, cream, greys, disabled, shadows, barrier |
| `lib/core/theme/app_gradients.dart` | Sky, per-variant faces, gloss, coin/heart radial gradients |
| `lib/core/theme/app_radii.dart` | button 20, panel 28, dialog 32, pill 999, cell 16, icon 18, tray 24 |
| `lib/core/theme/app_spacing.dart` | 4/8/12/16/24/32 + `minTouchTarget` 48 |
| `lib/core/theme/app_shadows.dart` | soft/panel/dialog shadows, `lip()`, lip height 6, press depth 4, inner highlight |
| `lib/core/theme/app_durations.dart` | fast/base/page/dialog/toast/count/pulse/background durations |
| `lib/core/theme/app_curves.dart` | `pop`, `bounce`, `squash`, `smooth`, `settle`, `pressDown` |
| `lib/core/theme/app_text_styles.dart` | Lilita One display styles + Fredoka body styles |
| `lib/core/theme/app_theme.dart` | ThemeData: M3 on, NoSplash, transparent highlight/scaffold, no page transitions |
| `lib/core/feedback/ui_feedback.dart` | `UiFeedback` interface + `NoopUiFeedback` |
| `lib/core/feedback/ui_feedback_provider.dart` | `uiFeedbackProvider` (Riverpod) |

## Typography, icons, shapes

| File | Purpose |
|---|---|
| `lib/shared_widgets/typography/outlined_text.dart` | Stroke + fill + shadow title/number text |
| `lib/shared_widgets/icons/app_icon.dart` | `AppIconType` enum, SVG/PNG loading with tint, 48 px PNG cap, safe fallback |
| `lib/shared_widgets/icons/painted_icons.dart` | Code-drawn hintBulb, eye, vibration, play, gift, noAds + fallback |
| `lib/shared_widgets/icons/heart_shape.dart` | Gradient heart path/painter |
| `lib/shared_widgets/icons/coin_shape.dart` | Gold coin painter |
| `lib/shared_widgets/icons/dice_shape.dart` | Rounded die with pips (silhouette mode for the background) |

## Background & layout

| File | Purpose |
|---|---|
| `lib/shared_widgets/backgrounds/bokeh_painter.dart` | 9 blurred bokeh circles + 3 dice silhouettes, one painter pass |
| `lib/shared_widgets/backgrounds/game_background.dart` | Sky gradient + drifting bokeh, single controller, RepaintBoundary, pauses on lifecycle |
| `lib/shared_widgets/layout/game_scaffold.dart` | SafeArea + background + top/bottom slots, keyboard inset, no AppBar |
| `lib/shared_widgets/layout/game_top_bar.dart` | HUD row with leading/trailing slots and title |

## Buttons

| File | Purpose |
|---|---|
| `lib/shared_widgets/buttons/pressable.dart` | `PressableScale` + `PressableSink` mixins — one press animation implementation |
| `lib/shared_widgets/buttons/game_button.dart` | Chunky 3D button: 5 variants, 3 sizes, icon, loading, disabled, expand, `GameButton.watchAd` |
| `lib/shared_widgets/buttons/icon_game_button.dart` | 52 px rounded-square icon button |
| `lib/shared_widgets/buttons/booster_button.dart` | Booster with count badge, disabled at 0 |

## Panels, dialogs, sheet, toast

| File | Purpose |
|---|---|
| `lib/shared_widgets/panels/game_panel.dart` | Light / dark / inset panel look |
| `lib/shared_widgets/panels/ribbon_header.dart` | Painted ribbon header + `GameSectionTitle` |
| `lib/shared_widgets/panels/game_bottom_sheet.dart` | Sheet + `showGameBottomSheet` (bounce slide, drag handle, drag-down dismiss) |
| `lib/shared_widgets/dialogs/game_dialog.dart` | Dialog shell + `showGameDialog` (blur barrier, ribbon tab, corner close, pop-in) |
| `lib/shared_widgets/dialogs/confirm_dialog.dart` | Confirm layout + `show` |
| `lib/shared_widgets/dialogs/info_dialog.dart` | Info layout + `show` |
| `lib/shared_widgets/dialogs/reward_dialog.dart` | Reward layout + reserved Lottie celebration slot |
| `lib/shared_widgets/dialogs/no_hearts_dialog.dart` | Out-of-hearts layout shell + `showNoHeartsDialog` |
| `lib/shared_widgets/feedback/game_toast.dart` | Overlay toast pill + serialised queue |

## Indicators & controls

| File | Purpose |
|---|---|
| `lib/shared_widgets/indicators/heart_indicator.dart` | Heart + count pill + countdown; `HeartIndicatorController.pulse()/breakHeart()` |
| `lib/shared_widgets/indicators/coin_indicator.dart` | Navy pill, tweened amount, green plus |
| `lib/shared_widgets/indicators/star_rating.dart` | 0–3 stars with staggered pop-in |
| `lib/shared_widgets/indicators/game_progress_bar.dart` | Glossy animated progress |
| `lib/shared_widgets/indicators/count_badge.dart` | Red circular badge |
| `lib/shared_widgets/indicators/game_loader.dart` | Bouncing dice dots |
| `lib/shared_widgets/controls/game_switch.dart` | Bouncing pill switch |
| `lib/shared_widgets/controls/game_slider.dart` | Styled slider |

## Routing & gallery

| File | Purpose |
|---|---|
| `lib/core/routing/game_page_transition.dart` | `gamePage`, `gamePopPage`, `gameRoute` helper |
| `lib/core/routing/app_router.dart` | GoRouter: `/` → `/dev/ui-gallery` |
| `lib/main.dart` | ProviderScope + MaterialApp.router + theme + text-scale clamp |
| `lib/features/dev_gallery/dev_gallery_screen.dart` | Scrollable gallery with text-scale slider |
| `lib/features/dev_gallery/gallery_section.dart` | Section shell + label |
| `lib/features/dev_gallery/sections/buttons_section.dart` | Variants, sizes, states, boosters |
| `lib/features/dev_gallery/sections/panels_section.dart` | Panels + ribbons |
| `lib/features/dev_gallery/sections/indicators_section.dart` | Hearts/coins/stars/progress with live controls |
| `lib/features/dev_gallery/sections/controls_section.dart` | Switches, slider, loader |
| `lib/features/dev_gallery/sections/overlays_section.dart` | Every dialog, sheet, toast |
| `lib/features/dev_gallery/sections/icons_section.dart` | Icon grid, all types and sizes |
| `lib/features/dev_gallery/release_placeholder.dart` | Release-build stub for `/` |

## Tests

| File | Covers |
|---|---|
| `test/ui/ui_test_helpers.dart` | `testApp`, `FakeUiFeedback`, font loading, fixed surface |
| `test/ui/game_button_test.dart` | Tap fires + feedback; disabled; loading; press; 48 px target; default no-op provider |
| `test/ui/booster_button_test.dart` | Badge count; disabled at 0; fires when stocked |
| `test/ui/game_dialog_test.dart` | Opens, close button, barrier dismiss, `dismissible: false` |
| `test/ui/game_switch_test.dart` | Toggle on/off, feedback, disabled |
| `test/ui/coin_indicator_test.dart` | Tween animates to new value; plus button |
| `test/ui/game_toast_test.dart` | Queue order, no overlap, no-overlay safety |
| `test/ui/golden_kit_test.dart` | Goldens: button variants, panel variants, heart, stars 0–3 |
| `test/widget_test.dart` | App boots into the gallery |
