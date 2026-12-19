# 03 — Home page design: big moving dice and two-line title

## 1. What I reported (shortened)

I want big moving dice and the title "Dice" on the first line and "Doku" below it, centered at the top, the same as in the app icon. Inspect the app icon source files (assets and platform icons) and describe the exact title style (font, colors, arrangement); report what home shows now. List home components, spacing, existing bobbing dice code and what can be reused. No design work — precise inventory and constraints (small phones, banner, text scale).

## 2. Current behavior

- **Home** (`lib/features/home/presentation/pages/home_page.dart`):
  - Top bar (lines 122–134): `CoinIndicator` left, `HeartIndicator` right + Settings icon button (48).
  - Body Column (lines 136–205): `Spacer(flex:2)`, `StaggeredEntrance(index:0)` with logo block, `Spacer(flex:1)`, PLAY block, `Spacer(flex:1)`, three/four round actions row, `Spacer(flex:1)`.
  - Logo block: `SizedBox(height: logoHeight)` where `logoHeight = (width*0.40).clamp(132,190)` (line 101); Stack centered with `_FloatingDice(animate)` and `GameLogo(width: (width*0.76).clamp(220,330), showDice:false)` (lines 139–158). Wrapped in `RepaintBoundary`.
  - `StaggeredEntrance` delays 60 ms per index, 320 ms slide/fade/pop (`staggered_entrance.dart`).
  - `_PlayBlock` (lines 213–247): width 240; `GameButton` label PLAY, `GameButtonSize.large` (height 64, icon 24) (`game_button.dart:20-29`); no idle pulse (comment line 224); press scale 0.95 + darker fill; release bounce.
  - `_FloatingDice` (lines 250–330): 3 dice `(2, Alignment(-1,-0.75), phase 0, size 42)`, `(6, Alignment(1,-0.35), phase 1.4, size 36)`, `(4, Alignment(0.72,0.85), phase 2.6, size 32)`; single 3200 ms repeating controller, `Curves.easeInOut`; vertical translate ±8 px and rotation ±0.08 rad; hidden when `animate=false`. Uses `DiceWidget`.
  - `HomeRoundAction`: Map, Reward (red dot), Shop, and No Ads (only when not owned); each has press animation via `PressableScale` (`home_round_action.dart:57-80`).
- **Title** (`lib/features/splash/presentation/widgets/game_logo.dart`): when `showDice:false`, it draws only a single `Text('DiceDoku')`, `maxLines: 1`, `AppTextStyles.titleGiant.copyWith(fontSize: width*0.135, color: AppColors.navy, height: 1.05)` (lines 94–105). No two-line "Dice"/"Doku". When `showDice:true` (splash), three dropping dice (values 1, 5, 3, size width*0.17) drop above the single-line title with a 3× dialog-duration controller and `AppCurves.bounce` (lines 29–125).
- **Bottom**: the persistent banner sits below the Navigator in `main.dart:143-146` and takes ~60–85 dp; Home has no version label.

## 3. Root cause

`home_page.dart:149-151` sets `GameLogo(showDice:false)` and `game_logo.dart:94-105` hard-codes one `Text('DiceDoku')` in navy. The icon's two-line yellow title is not represented anywhere in Flutter code; the only moving dice are three small decorative `DiceWidget`s with fixed sizes/positions (`home_page.dart:292-296`).

## 4. Evidence

- Level: **CODE-ONLY** for UI; **MEASURED** for icon pixels; screenshot `screens/home_golden_420x900.png` (existing golden, not visually reviewed by me).
- Icon analysis (`screens/audit_icon.log`, `audit_icon2.log`):
  - `assets/dice-doku.png` is 1024×1024 ARGB. Background pixel (2,3) is `#020392`, matching adaptive background `#020292` (`android/app/src/main/res/values/ic_launcher_background.xml` or equivalent).
  - Dominant colors: blue variants, yellow (`#FFE000`, `#FFC000`), cream (`#FFE0C0`, `#FFFFE0`), dark orange/red outline/pips.
  - ASCII thumbnail shows a rounded blue square; two lines of chunky yellow title **"Dice"** (top) and **"Doku"** (below) at the top/upper center; three dice below (large cream/white die center, smaller yellow dice left/right, dark red pips).
  - Platform icons: adaptive foreground `android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png` has blue corner pixels (blue baked into full foreground over blue adaptive background); legacy mipmap and iOS 1024 match the source.
  - I described the icon from pixel/ASCII analysis, not by viewing it. Exact font name cannot be determined from pixels; it is a heavy rounded/chunky rounded display face with thick dark outline.
- Current home: single navy line "DiceDoku" + three small dice (values 2/6/4, sizes 42/36/32).

## 5. What the fix would need

- Decide whether to use the icon art directly (cropped title/dice image) or draw the wordmark in code with the game font; check license/asset availability for the display font.
- Replace `GameLogo` usage on Home with a two-line title ("Dice" then "Doku") centered at top, yellow fill with dark outline, matching icon proportions (icon title occupies roughly upper half above the three dice).
- Make the three dice bigger and layered around/under the title; reuse `_FloatingDice` controller (one 3200 ms ticker, 4 repaint layers → keep inside one `RepaintBoundary`) and `DiceWidget`, or reuse `_DroppingDie` if a drop-in is wanted.
- Keep splash `GameLogo(showDice:true)` behavior consistent or update both; do not duplicate text layout logic in two places.
- Respect reduce motion/system flag (issue 20) and `MediaQuery` text scale: title should scale or clamp like other text; verify at 360×640 with 85 dp banner.
- Keep top bar and bottom actions untouched; adjust Spacer/logoHeight to avoid overflow on 360×640 with 1.5 text scale.
- Use semantic label "DiceDoku" on the title; exclude decorative dice.

## 6. Rules and validations

- Home shows centered "Dice" over "Doku" in the icon's yellow/outline style with three visible dice; no overflow at 360×640, 390×844, 430×932, 1.0 and 1.5 text scale, with 60 and 85 dp banner.
- Existing Home actions (PLAY, Map, Reward dot, Shop, No Ads when not owned) stay reachable and unchanged in behavior.
- Only one looping animation on Home (the dice), respects motion settings, no new package.
- Splash still shows its logo without regression; goldens updated intentionally.

## 7. Tests to add

- Widget test: Home has two title lines "Dice" and "Doku" (or semantic label + two text widgets) and three dice widgets; title is centered above the dice.
- Golden at 420×900 and 360×640; layout test at 1.5 text scale + banner height.
- Reduce-motion test: no animation ticker running when disabled.
- Splash golden/behavior test if `GameLogo` changes.

## 8. Risks and side effects

- Using the full app icon image on Home can look pixelated on high-DPI/large phones and duplicates icon assets; cropping coordinates may break on different aspect ratios.
- Larger dice + two-line title may collide with top bar or PLAY on small screens with banner; need layout test.
- `GameLogo` is used by Splash and tests (`test/splash`, goldens); changing its default can break existing goldens.
- Text scaling clamp is 1.0–1.5 in `main.dart:136`; title style must not bypass it.

## 9. Open questions

- Exact icon title font: do you have the font file/license, or should we recreate it from the PNG?
- Should the dice sit behind the title (overlapping) like the icon, or below it?
- Should the dice drop in once on first open, then bob continuously? Recommendation: short drop-in then gentle bob.
