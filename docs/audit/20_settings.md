# 20 — Settings

## 1. What I reported (shortened)

(a) Privacy Policy and Terms of Use should be two small underlined text links at the very bottom of the screen (below the version label if any), not rows inside a section; keep ONE settings section (no separate cards); (b) remove the Reduce motion setting. Inventory the settings page layout and rows today; the privacy options row, language row, restore purchases, reset progress, credits, rate row, version label; where Privacy policy and Terms texts come from (placeholder InfoDialog? URL?) and whether real URLs exist; every place that reads `reduceMotion` (lottie policy, map walk, finish hop, tutorials, confetti, any controller), the persisted setting field and what happens to saved values; whether to follow system accessibility "remove animations" flag (`MediaQuery.disableAnimations`) instead, and what that would change. List l10n keys that become unused.

## 2. Current behavior

### Settings page layout (`lib/features/settings/presentation/pages/settings_page.dart`)

- `GameScaffold` with `PageHeader(title: settingsTitle, onBack: context.backOrHome())` and a `ListView` (padding top sm, bottom xl) of `StaggeredEntrance` children (`animate = !settings.reduceMotion`, line 58):
  1. **GamePanel 1** (lines 77–123): rows Music (switch), SFX (switch), Haptics (switch + subtitle `settingsHapticsSub`), **Reduce motion** (switch + subtitle `settingsReduceMotionSub`). Each row `SettingsRow` with leading icon and trailing `GameSwitch`.
  2. `SizedBox(height: md)`, **GamePanel 2** (lines 130–176): Language row (subtitle current language, opens `showLanguageSheet`), Restore purchases row (`_restore` guarded by `_restoring`, subtitle spinner; calls purchase service restore + `showRestoreResultToast`), `PrivacyOptionsRow()` (only visible if UMP `consent.privacyOptionsRequired`, `privacy_options_row.dart:14-35`; opens `consentService.showPrivacyOptions()`), **Privacy policy row** (opens `InfoDialog.show(title: settingsPrivacyTitle, message: settingsPrivacyBody)` lines 148–156), **Terms of service row** (InfoDialog with `settingsTermsBody`, lines 157–164), **Rate row** (icon `coinOrStar`, toast `toastRatingNotConnected`, lines 165–172).
  3. `SizedBox(height: lg)`, **Reset progress** danger `GameButton` (lines 178–202) with `ConfirmDialog`, calls `profileProvider.notifier.resetProgress()` and toast `toastProgressReset`.
  4. `SizedBox(height: md)`, version `Text(l10n.settingsVersion)` centered caption navy 55% (lines 203–211), `settingsVersion` = "DiceDoku v1.0.0 (mock)" (`app_en.arb:217`), then `SizedBox(height: sm)`.
- No Credits row anywhere: `credits_page.dart` and `goCredits()` exist but are unreachable from Settings/Home (`app_navigation.dart:17`), extra finding.
- Two separate `GamePanel` cards, plus Reset button and version/links outside panels; not one section. The version label sits just above the banner slot (comment line 203).

### Privacy/Terms sources

- Both are placeholder InfoDialogs with l10n strings, no URLs, no assets:
  - `settingsPrivacyTitle` = "Privacy" (`app_en.arb:149`), `settingsPrivacyBody` = "Mock policy text. The real policy page is added in a later step." (`app_en.arb:153`).
  - `settingsTermsTitle` = "Terms" (`app_en.arb:164`), `settingsTermsBody` = "Mock terms text. The real terms page is added in a later step." (`app_en.arb:165`).
- `SettingsRow` renders them as full icon+label rows, not small underlined links.
- `InfoDialog` (`shared_widgets/dialogs/info_dialog.dart:10-61`) has default `actionLabel = 'Got it'` hard-coded (no l10n), title/icon/message/single button.
- No real privacy policy URL or terms URL exists in code/assets/docs (search found none). App has no webview usage for these (webview_flutter_android is a transitive dependency for ads/UMP); in-app legal pages or external URLs need owner content.

### Reduce motion field and consumers

- Persisted: `SettingsState.reduceMotion` default false (`lib/features/settings/domain/settings_state.dart:9,17`); JSON key `'reduceMotion'` written in `toJson()` line 36, read in `fromJson` lines 43–45; `props` includes it line 49; `SettingsController.setReduceMotion` line 40 persists. Fake/real settings store writes settings JSON.
- Page toggle: `settings_page.dart:114-122`; `animate` line 58.
- Consumers (grep counts across lib/test):
  - `lib/features/map/presentation/pages/level_map_page.dart` (12 uses: `_reduceMotion` lines 108–111, scroll animate 219/237, chunk pulse 567, confetti 592, avatar 663/666, unlock animation start);
  - `lib/shared_widgets/lottie/game_lottie.dart` (9) + `lottie_policy.dart` (2): Lottie policy/fallbacks;
  - `lib/features/game/presentation/pages/level_complete_page.dart` (9: chest bob, chest open fallback animation, etc.);
  - `lib/features/dev_gallery/lottie_lab_preview.dart` (5), `lottie_lab_page.dart` (3), `map_lab_page.dart` (3), `map_providers.dart` (4) — dev labs;
  - `lib/core/feedback/app_game_events.dart` (4: win stagger ticks skip);
  - `lib/shared_widgets/dialogs/game_dialog.dart` (3: dialog transition);
  - `lib/features/map/presentation/widgets/map_avatar.dart` (3);
  - `lib/features/shop/presentation/pages/shop_page.dart` (1), `home_page.dart` (1: `_FloatingDice`/StaggeredEntrance `animate`), `game_page.dart` (1), `daily_reward_dialog.dart` (1), `settings_page.dart` (2), `settings_controller.dart` (1);
  - Tests: `test/lottie/lottie_policy_test.dart` (7), `test/map/map_lab_toggles_test.dart` (4), `map_walk_test.dart` (3), `map_reduce_motion_test.dart` (3), `test/audio/app_game_events_test.dart` (3), `lottie_test_app.dart` (2), `integration_reward_test.dart` (2), `game_lottie_test.dart` (2), `lottie_lab_test.dart` (1), `integration_tutorial_test.dart` (1), `integration_complete_test.dart` (1).
- `MediaQuery.disableAnimations` is **not read anywhere** in `lib/` or `test/` today (grep 0 matches). System "Remove animations"/transition scale is therefore ignored.
- Saved values: existing users with `reduceMotion: true` in settings JSON. Removing the field must keep `fromJson` tolerant (ignore unknown key) or migrate settings store; if respecting system flag, their saved preference is discarded unless mapping decided. Settings JSON schema isn't versioned by profile schema (separate `settings.json` store); dropping key is backward tolerant if `fromJson` stops reading; old file extra key is ignored by manual parser.

### Unused l10n keys after changes

- `settingsReduceMotion`, `settingsReduceMotionSub` (`app_en.arb:121-130`) become unused if toggle removed.
- `settingsPrivacy` and `settingsTerms` may remain if links use same labels (but style changes to small underlined text links, not rows). `settingsTermsTitle`/`settingsTermsBody`/`settingsPrivacyTitle`/`settingsPrivacyBody` become unused if links open real pages/URLs instead of InfoDialogs; `settingsPrivacy` label text "Privacy policy" and `settingsTerms` "Terms of service" likely still used.
- If Rate row removed/repurposed: `toastRatingNotConnected` (`app_en.arb:673`) becomes unused.
- `settingsVersion` stays (version label).
- Existing unused legacy keys already in arb: `shopHintsTitle/Sub` (`285-290`), `shopClearTitle/Sub` (`293-298`) (not settings, note in extra/coin map); `settingsHapticsSub` stays if haptics subtitle kept.
- `InfoDialog` default `'Got it'` hard-coded may become unused if no InfoDialog remains; check other callers (Terms/Privacy are its main users; maybe language/etc.).

## 3. Root cause

`SettingsPage` builds two `GamePanel`s (`settings_page.dart:77,130`), includes a Reduce motion `SettingsRow` inside panel 1 (`114-122`), and renders Privacy/Terms as `SettingsRow`s opening placeholder `InfoDialog`s (`148-164`) using mock l10n text with no URL. Reduce motion is a custom persisted setting read directly from `settingsProvider` in map/Lottie/dialog/home/game/daily/shop/app-events rather than system `MediaQuery.disableAnimations`; no system flag support exists. Version label is in `ListView`, not bottom-pinned alongside links.

## 4. Evidence

- Level: **CODE-ONLY** (source + grep counts). No runtime probe; baseline tests/goldens pass. Existing `screens/settings_golden.png`, `docs/reference/part_b_settings_ru.png` show current state (not viewed by me).
- Grep counts for `reduceMotion`: 39 matches across 14 lib files + 14 test files (list above); `disableAnimations`: 0 matches.
- No real URLs found. `pubspec.yaml` has no `url_launcher` (needed for external privacy/terms links if chosen).

## 5. What the fix would need

- **Layout**: one `GamePanel` (or one section without separate cards) containing Music, SFX, Haptics, Language, Restore purchases, Rate/Privacy options (conditionally), and Reset progress placement (decide whether Reset stays in same section or as danger button below); remove second panel/card and spacing between panels. Keep one settings section per request; owner wording "ONE settings section (no separate cards)" — likely one panel with all rows, reset maybe below as button.
- **Reduce motion removal**: delete the row from `settings_page.dart:114-122` and `setReduceMotion` usage; remove/handle `SettingsState.reduceMotion` field and JSON read/write (keep tolerant fromJson ignoring old key; or leave field inert but unused — better remove and ignore). Decide mapping for old saved `true` (likely ignore; system setting takes over).
- **System accessibility**: replace all `settings.reduceMotion` reads with `MediaQuery.disableAnimationsOf(context)` (or `MediaQuery.of(context).disableAnimations`) at widget level, plus `WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations` where no BuildContext (controllers/map controller/app events). This affects: map walk/pulse/unlock/confetti/avatar, Lottie policy, GameDialog transitions, Level Complete chest bob/open/confetti, Home floating dice/StaggeredEntrance, Shop, Daily dialog, GamePage, AppGameEvents win stagger, dev labs (optional: labs can keep local toggle for debugging). Ensure rebuild on system setting change (MediaQuery updates).
- **Privacy/Terms links**: remove both `SettingsRow`s from panel; add two small underlined `TextButton`/`InkWell` text links side by side centered at very bottom of ListView **below version label** (if version kept) with semantics link role; style caption/body small, underline; tap opens real destination. Decide in-app pages vs external URL: owner must provide real Privacy Policy and Terms of Use URLs/content; add `url_launcher` if external, or local markdown/in-app page widget; no mock text. Remove placeholder InfoDialog calls and unused l10n keys (`settingsPrivacyTitle/Body`, `settingsTermsTitle/Body`; keep `settingsPrivacy`/`settingsTerms` link labels). If links external, add Android `<queries>` for https intent and iOS LSApplicationQueriesSchemes not needed for https; handle failure toast.
- **Version label**: keep at bottom above links (`settingsVersion`); ensure order: ... Reset, version, links (below version) as requested.
- **Rate row**: tie to #19: open store listing directly or remove; remove placeholder toast key if unused.
- **Privacy options row**: keep conditional UMP row (legal requirement for EEA); if no row now, ensure it still appears when required inside the single panel.
- Clean up `InfoDialog` `'Got it'` hard-code if InfoDialog becomes unused; or localize default.
- Update tests/goldens (`settings` golden, settings tests, lottie/map/audio tests using `reduceMotion` override, `map_reduce_motion_test`, lab tests) and docs if any.

## 6. Rules and validations

- Settings shows one section (no second card); rows: Music, SFX, Haptics, Language, Restore purchases, Privacy options (only when required), (Rate if kept), Reset progress; no Reduce motion row; no separate Privacy/Terms rows inside section.
- Privacy Policy and Terms of Use appear as two small underlined links at very bottom, below version label if present; both open real content/URL (no placeholder text); accessible link semantics; tap targets ≥ 48 dp or padded.
- Reduce motion persisted field no longer affects behavior; saved `settings.json` with `reduceMotion` loads without error; app follows system `MediaQuery.disableAnimations` everywhere motion was gated (map walk, confetti, chest, Lottie, dialogs, Home dice/stagger, win stagger).
- No regression: Music/SFX/Haptics toggles persist and apply live; Language opens sheet and changes locale; Restore purchases shows result toast with spinner guard; Reset shows confirm and resets profile; version label present; layout fits 360×640 with banner without overflow and works at 1.5 text scale.
- l10n: no unused keys left for removed features; no hard-coded English in new links/dialogs.

## 7. Tests to add

- Widget/golden test: Settings has single panel, no Reduce motion row, Privacy/Terms links below version, both open expected destination/fake launcher, conditional PrivacyOptionsRow only when UMP requires, reset flow still works.
- Tests with `MediaQuery(data: MediaQueryData(disableAnimations: true))` for map walk/pulse, Home dice/stagger, chest bob/open, Lottie policy, GameDialog, AppGameEvents: no animations/tickers advance; with false: animations run.
- Settings state migration test: old JSON `{reduceMotion:true,...}` loads; new JSON has no key (or inert); toggles still persist.
- Layout test at 360×640, 390×844, 430×932, text scale 1.5 with banner; golden update.
- Test no leftover l10n keys used/unused? A simple grep/test for removed keys optional.

## 8. Risks and side effects

- Many files read `settings.reduceMotion`; replacing with MediaQuery requires context or platformDispatcher and careful handling in non-widget classes (map controller? it currently receives flags from page; app events constructed with `reduceMotion` from settings provider in providers — need switch to platform accessibility or pass from widget). Missing one consumer leaves animation ignoring system setting.
- Existing users who enabled Reduce motion in-app now follow system setting; if system animations are on, their motion comes back unexpectedly — owner should know.
- Removing `InfoDialog` placeholder leaves no legal page until real URLs/content are supplied; launch blocker until privacy policy/terms exist (store requires privacy policy URL for Play Console too).
- Adding external link launcher adds plugin/Android queries; could fail on devices without browser (handle).
- Removing second panel changes scroll/layout; reset button/version/links might be below fold on small screens + banner (ListView scrolls; verify links reachable and "very bottom" requirement satisfied).
- Tests referencing `settings.reduceMotion` overrides in map/lottie/audio will break; update intentionally (test coverage for system flag must replace them).

## 9. Open questions

- Privacy/Terms destination: external URLs (provide exact URLs) or in-app text pages (provide copy)? Recommendation: external https URLs via `url_launcher`; also needed for Play Console privacy policy field.
- Keep Rate row in the single section or move/remove it (tied to #19)? Recommendation: keep a small "Rate us" row that opens store listing directly, or remove until #19 popup; do not keep dead toast.
- Reset progress placement: inside the one section as a danger row, or below section as button (current)? Recommendation: below the section as danger button (still one settings section).
- Should old persisted `reduceMotion=true` be ignored or migrated once into something? Recommendation: ignore/drop; system accessibility is source of truth.
- Keep version label? It says "(mock)" — update to real version at launch.
