# 07 — Tutorials and explanations

## 1. What I reported (shortened)

(a) Level 1 has no explanation. Describe what exists today in `TutorialOverlay` and what a proper animated explanation of the rules must teach (clues, placing dice from tray, sums, matching turns green, empty cells fine, locked dice), and what widgets/animation code can be reused.
(b) Clear Decoys (level 11) and Reveal (level 16) introduction: reproduce and explain why the dimmed overlay/spotlight are misplaced and why the "OK/Got it" button ends up below the ad banner where it cannot be pressed. Check coordinate space (route overlay vs BannerHost Column), safe area/banner height, target rect computation (GlobalKey/RenderBox/ancestors), text scale, bubble placement, overlap with banner. Check whether Reveal has a tutorial and whether chips and tutorials trigger together. Provide screenshots from a reproduction.

## 2. Current behavior

- **Level 1 tutorial**: `game_page.dart:123-130` starts `_tutorialActive` when `level == 1`, `!profile.level1TutorialSeen`, and no saved active tutorial. It renders `TutorialOverlay` (`game_page.dart:701-721`) with two `TutorialStep`s: target `_trayKey` text `gameTutorialPlace`; target `_boosterKey` text `gameTutorialBoosters`. `onDone` marks `level1TutorialSeen` and clears active flag. There is **no rules explanation** for clues, sums, green matching, locked dice or empty cells — only two spotlight steps with text.
- **TutorialOverlay** (`lib/shared_widgets/overlays/tutorial_overlay.dart`):
  - Finds target via `GlobalKey` and `RenderBox` (lines 44–71), inflates target by `AppSpacing.sm`.
  - `build` uses `final size = MediaQuery.sizeOf(context)` (line 80), which is the **full window height**, while the route is clipped by `Expanded` above the banner.
  - Hand: positioned `top: spotlight.bottom - 6`, 44×44 (lines 96–103).
  - Bubble: `top = spotlight == null ? size.height*0.4 : (spotlight.bottom + 56).clamp(0.0, size.height - 200)` (lines 105–107). Button label hard-coded `'Got it'`/`'Next'` (lines 121–122).
- **Clear Decoys tutorial** (`lib/features/game/presentation/widgets/clear_decoys_tutorial.dart`): only on level 12 (`game_page.dart:295-303`; note request says level 11 but code starts at 12, matching `BoosterUnlockConfig.clearDecoys = 12`). It computes spotlight with a 6 px inflate (line 45), hand `top: spotlight.bottom - 6` (lines 78–83), bubble `top = (spotlight.top - 116).clamp(AppSpacing.xl, size.height - 140)` (lines 87–89) using full `MediaQuery.sizeOf` height. Overlay is inside the route Stack (`game_page.dart:695-700`), so its bottom is cut at the route bottom (window height − banner − inset).
- **Reveal tutorial**: none. `game_page.dart` has no level 16 tutorial widget/flag; only `BoosterUnlockConfig.reveal = 16` and `NewFeatureChip`.
- **Chips**: `_featureRow` (`game_page.dart:310-337`) shows up to two `NewFeatureChip`s for `SectionFeatureConfig.newAt(level)` (unlock level + next 2 levels, `section_features.dart`: `newChipLevels = 3`). On level 11 it shows limited moves/decoys/chest chips; on level 12 Clear Decoys; on level 16 Reveal. Chips and Clear Decoys tutorial **do** trigger together on level 12 (tutorial overlay sits above the chip row). `_newChipVisible` is only checked in `_useClearTutorial`? (flag is synced).
- **Why bubble/button goes below banner**: `TutorialOverlay` clamps the bubble against `MediaQuery.sizeOf` (891 dp), not the route height (~891 − 85 − inset ≈ 782 dp). The bubble is painted inside the route Stack and clipped at the route bottom; the button inside it lands under/behind the banner area. The hand is positioned entirely below the overlay bottom for level 12.

## 3. Root cause

Both overlays compute positions from the full window `MediaQuery.sizeOf(context).height` (`tutorial_overlay.dart:80,105-107`; `clear_decoys_tutorial.dart:50-51,87-89`) while the banner is a sibling below the Navigator in a Column (`main.dart:143-146`), so overlay coordinates exceed the route's real height. The overlay does not measure its own constraints (`LayoutBuilder`/RenderBox) and has no re-measure on layout/banner/text-scale change. The hand/bubble placement for low targets (`spotlight.bottom - 6`, fixed 56/116 offsets) places them below the route bottom. Level 1 has no rule-teaching content and Reveal has no tutorial at all.

## 4. Evidence

- Level: **REPRODUCED** with temporary widget test `test/audit_tutorial_probe_test.dart` (deleted). Log `screens/audit_tutorial.log`. Sizes includes 360×640, 390×844, 420×900, 430×932; banner-host height 60 dp in fake mode. Coordinates in logical px:
  - **Level 12** at 360×640: overlay height = 640−60 = 580; spotlight around Clear Decoys `[181.2,476.0 78×94]`, bottom 570; bubble `[24,360 312×112]`, bottom 472 (no overflow); hand `[198.2,564 44×44]`, bottom **608** → **28 px below overlay bottom 580** (clipped/hidden behind banner). At 420×900: overlay bottom 840, hand bottom **868** (28 below). At 430×932: overlay bottom 872, hand bottom **900** (28 below). At 390×844: overlay bottom 784, hand bottom **812** (28 below).
  - **Level 1** at 360×640: both steps bubble `[24,440 312×166]`, bottom **606** vs overlay bottom 580 → **26 px overflow**; step 2 hand `[158,566 44×44]`, bottom **610** → **30 px overflow**. At 430×932: step 1 bubble bottom **898** vs overlay bottom 872 → **26 px overflow**; step 2 bubble bottom **876** vs 872 → **4 px overflow**; hand step 2 bottom **902** → **30 px overflow**.
  - Note: the "Got it/Next" button is part of the bubble; when the bubble overflows the route bottom, the button sits behind the banner (not tappable). Raw lines in the log.
- Screenshots (not reviewed visually by me; generated for the owner):
  - `screens/tutorial_level1_360x640.png`
  - `screens/tutorial_level12_360x640.png`
  - `screens/tutorial_level12_420x900.png`
  - existing `screens/tutorial_level12_reference.png`
- Code lines: above. `features/` chip refs as above.

## 5. What the fix would need

- Measure overlay bounds with `LayoutBuilder`/`RenderBox` of the route/stack (not `MediaQuery.sizeOf`) and re-measure on constraints, banner height, safe-area and text-scale changes; keep target rects relative to the same stack (`RenderBox.localToGlobal` then convert to overlay coordinates with the overlay's own RenderBox).
- Place hand above the target when there is no room below; place bubble above the spotlight when `spotlight.bottom + bubbleHeight > routeHeight`, otherwise below; clamp inside route bounds; never draw under the banner area.
- Replace hard-coded `'Got it'/'Next'` with l10n keys.
- Level 1: replace/extend the 2-step overlay with a short animated rule explanation: highlight a clue tile (sum), show a tray die being placed into an empty cell, show a line turning green when matched, show a wrong sum/mismatch, show an empty cell is allowed and locked dice cannot move; reuse `TutorialOverlay`, `TutorialHandPointer`, `GameLottie`/`ConfettiLayer`, `DiceWidget`, `AnimatedClueTile`, `Locks`/die kinds, and `PressableScale`; keep it dismissible/skippable and one-time persisted (`level1TutorialSeen`).
- Add Reveal tutorial at the unlock level (decide 16) with spotlight on Reveal button; ensure chips and tutorial don't both demand attention (show chips after tutorial, or keep chips visible but non-blocking).
- Align unlock levels with issue 14 (Clear Decoys 11 vs 12 is a conflict; tutorial should follow the chosen value).
- Respect motion policy (issue 20).

## 6. Rules and validations

- At 360×640, 390×844, 420×900, 430×932 and 1.0/1.5 text scale, bubble and its button are fully inside the route above the banner; hand is visible and does not overlap the banner.
- Spotlight rectangle covers the intended booster/tray target; overlay blocks all other input except the allowed tutorial action.
- Level 1 tutorial teaches all listed rules and is marked seen after completion; resume during tutorial keeps it active (`level1TutorialActive` saved).
- Clear Decoys tutorial triggers once per player at the chosen level; Reveal tutorial triggers once per player at its unlock level.
- Chips and tutorial trigger together without overlap/blocking; no chip behind the overlay is required to be tapped.

## 7. Tests to add

- Geometry tests at the 4 sizes + text scales: overlay widget rect inside route; bubble/button/hand within overlay bounds; spotlight rect equals target rect inflated.
- Level 1 step-through test: each rule step completes and marks seen; skip works; persisted flag.
- Level 12 Clear Decoys test: tap on spotted button consumes free Clear Decoys and closes tutorial; second visit does not show it.
- Level 16 Reveal tutorial test: appears once, spotlights Reveal, completes.
- Golden screenshots for level 1, 12, 16 at 360×640 and 420×900 with banner.

## 8. Risks and side effects

- Changing overlay positioning touches level 1 and Clear Decoys tests and goldens (`test/tutorial`, `test/ui`, `test/pages`).
- A longer animated level 1 tutorial delays first play; must remain skippable and not cost hearts (levels 1–10 free).
- If banner height changes (issue 6), overlay re-measure must adapt.
- Changing Clear Decoys unlock from 12 to 11 shifts the tutorial trigger and `SectionFeatureConfig`; tests asserting level 12 need update.

## 9. Open questions

- Should Clear Decoys tutorial trigger at level 11 (if unlock moves to 11) or stay at 12?
- Should level 1 tutorial be forced (block input) or skippable with Skip? Recommendation: skippable, one-time, remembered.
- Should Reveal tutorial be a spotlight on the button only, or explain hidden "?" clue reveal conditions too? Recommendation: both, short.
