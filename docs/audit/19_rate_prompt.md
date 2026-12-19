# 19 — Rate prompt

## 1. What I reported (shortened)

After level 16 show a rate popup; if the player taps any star, open the game's Play Store page. Check whether `in_app_review` package or Play Core review API is in the project (it is not). Describe options with facts from package docs: (a) official in-app review flow (quota, cannot know rating, cannot force, cannot test reliably), (b) custom popup with 5 stars that opens store listing (`market://` / `https://play.google.com/store/apps/details?id=...`) via `url_launcher` or `in_app_review.openStoreListing`. State Google Play policy points on review prompts (no incentives, no rating gating: don't ask low raters to send feedback privately instead of store, consistent prompt for everyone) and say whether "tap a star opens the store" complies. Recommend one and list rules to decide: when (after completing level 16 once, again after N days/levels?), how often (never more than X), "Later"/"Never ask again", never during ads/tutorials, persistence in profile (schema v5 fields), iOS behavior. Questions for me.

## 2. Current behavior

- Dependencies (`pubspec.yaml`): no `in_app_review`, no Play Core review dependency, no `url_launcher` (verify pubspec; current settings Rate only shows a toast). App uses `url_launcher`? Not present in audit reads; if present, only for links. No store listing URL or app package id constant found in UI.
- Settings Rate row (`settings_page.dart:165-172`): `SettingsRow(icon: coinOrStar, label: settingsRate, onTap: () => showGameToast(context, l10n.toastRatingNotConnected))`. l10n `toastRatingNotConnected` = "Store rating is not connected yet".
- No rate popup, no star widget, no profile fields for rate prompt (`player_profile.dart` fields list has none: firstLaunchUtc, lastInterstitial, etc.).
- After level 16: `LevelCompletePage` shows completion, chest card (locked until 11 / progress), Continue/Home; no rating prompt. There is no trigger hook after level 16.
- Profile schema is v4 (`GameEconomyConfig.schemaVersion = 4`, `profile_migrations.dart`). No v5 yet.

## 3. Root cause

Rating prompt feature was never implemented: only a placeholder Settings row exists (`settings_page.dart:165-172`), and no dependency/store-listing integration or profile persistence fields exist.

## 4. Evidence

- Level: **CODE-ONLY** for project state; **documentation facts** from web search below.
- Project files above; `pubspec.yaml` baseline read earlier shows no in_app_review/url_launcher (confirm with grep before fix).
- Sources (viewed 2026-12-19 via web search):
  - Pub.dev `in_app_review` docs (`https://pub.dev/documentation/in_app_review/latest/`): plugin shows system review popup via Android In-App Review API and iOS `requestReview`; warns "should not be used frequently" because underlying APIs enforce strict quotas; use sparingly after user experienced app; avoid triggering via a button because quota may suppress it; testing `requestReview()` on Android isn't simple (emulator/physical device); provides `openStoreListing` deep link alternative.
  - Android Developers `In-App Reviews API` (`https://developer.android.com/guide/playcore/in-app-review`): time-bound quota, value unpublished and changeable; calling `launchReviewFlow` more than once in a short period (e.g. less than a month) might not show dialog; "you should not have a call-to-action option (such as a button) to trigger the API ... redirect the user to the Play Store instead"; completion listener doesn't say whether user reviewed or dialog shown.
  - Android Developers testing (`https://developer.android.com/guide/playcore/in-app-review/test`): testing requires internal test track/internal app sharing with a Play-account device, app downloaded from Play Store, no existing review; quota limits not enforced on internal test track; `FakeReviewManager` for unit tests.
  - Apple HIG Ratings and reviews (`https://developer.apple.com/design/human-interface-guidelines/ratings-and-reviews`): system shows prompt at most 3 times per 365 days; calling request doesn't guarantee appearance; avoid pestering; prefer system prompt. Apple deprecates `SKStoreReviewController` in iOS 18 in favor of `AppStore.requestReview`.
  - Google Play User Ratings, Reviews and Installs policy (summarized by sources incl. Play Console Help 9898684): prompt honestly, no incentives for ratings/reviews, no deceptive popups or forcing ratings, no rating gating; don't ask only happy users or route low raters away from the store; reviews must not contain incentives/codes/links.
  - Third-party summary of policies (futigo.io, premiumappdrops.com) confirms quotas, no feedback on rating, policy bans.

## 5. What the fix would need

- **Recommendation: custom in-app popup + store listing** (satisfies "tap any star opens Play Store", works identically on Android/iOS, testable, deterministic timing). Add `url_launcher` (or use `in_app_review.openStoreListing` if adding that package) and open `https://play.google.com/store/apps/details?id=<applicationId>` (or `market://details?id=...` with https fallback) on Android; App Store URL on iOS.
- Popup: 5 tappable stars, title/question, "Later" and "Never ask again" actions. Any star tap (1–5) opens store listing and closes popup; do **not** branch on low stars (no private feedback for ≤3 stars), no incentives, same prompt for all users. Semantics labels per star ("Rate N stars"), accessible touch targets.
- Trigger: after completing level 16 once (on Level Complete after rewards/chest interactions, before leaving? or on returning Home?), never during ads, interstitials, tutorials, active drag, or before level 16; if possible delay until after any interstitial/chest dialog. Define once-per-level completion and eligibility: only first completion of level 16 (`highestCompleted >= 16`, grant `win-16`/first-time).
- Frequency rules (owner decide): never more than once per N days (e.g. 30 days) and/or levels (e.g. every 10 levels), max 2–3 lifetime; "Never ask again" permanent; "Later" snooze (e.g. 3–7 days or next session). Recommend: first after level 16 first completion; repeat no more than once per 30 days and max 3 prompts total; remove after "Never".
- Persistence (profile schema v5, bundle with other fixes): add fields e.g. `ratePromptLastShownUtcMillis` (int?), `ratePromptCount` (int), `ratePromptNever` (bool), maybe `ratePromptCompletedLevels`/`ratePromptLastLevel` (int), `ratePromptStoreOpened` (bool optional). Add migration v4→v5 defaults (last null, count 0, never false); keep old saves loading. Do not store star rating (cannot know store rating and no need).
- Settings Rate row: either open store listing directly (allowed: a permanent "Rate us" entry should go to store, Google docs) or remove placeholder toast; decide. If no rating popup shown, Settings row can still open store listing.
- If choosing official `in_app_review` flow instead: add package, call `requestReview()` at the same trigger (not from a button), still add profile fields for gating, no star UI, no guaranteed dialog, no rating knowledge; on iOS system limits 3/year. Cannot combine a custom star popup with official API correctly (don't call requestReview after custom stars; policy risk).
- Store URLs: centralize app id/URL in a config or use `in_app_review.openStoreListing`; handle `canLaunchUrl` failure with toast, no crash. Android manifest needs `<queries>` for `market://` if using url_launcher (existing manifest already has PROCESS_TEXT queries only).
- iOS: same custom popup opens App Store listing URL (`https://apps.apple.com/app/id<APP_ID>` or `itms-apps://...`), no ATT/Play quota concerns; decide after iOS app id exists. Never call review API if custom popup.
- Testing: widget tests with fake URL launcher/review service and fake clock; manual device check on internal test track only if official flow.

## 6. Rules and validations

- Popup appears only after first completion of level 16 (or chosen eligible moment), never during an ad, interstitial, tutorial, dialog, or before level 16; not twice in one session.
- Tapping any star (1–5) opens the correct store listing once and closes popup; no star gating, no private feedback path for low ratings, no incentive offered.
- "Later" closes and re-asks only after snooze period; "Never ask again" suppresses future prompts permanently and persists; frequency/lifetime caps respected across restarts and clock changes (clock rollback guard like hearts).
- Profile schema v5 loads old v4 saves with defaults; save round-trips new fields; reset progress policy for rate fields decided (likely keep "never ask again"? decide).
- Settings Rate either opens store listing or is removed; no dead toast; semantics and l10n keys for all strings.
- Opening store fails gracefully (no crash, toast) when no store app/browser available.
- No incentive/gating in copy; consistent prompt for everyone.

## 7. Tests to add

- Pure eligibility tests with fake clock for level <16, first completion 16, snooze/later, never, max count, days/levels thresholds, rollback.
- Widget tests: popup star taps (each 1–5) call store-launch once with correct URL/package; Later/Never behavior; not shown during ad/tutorial/chest dialog state; screen-reader labels.
- Migration tests v4→v5 defaults and round-trip.
- Store-launch failure test (fake launcher throws/false → toast, no crash).
- If official flow chosen: unit test wrapper with FakeReviewManager; manual internal-track checklist documented (cannot reliably automate).

## 8. Risks and side effects

- Custom "tap any star opens store" is compliant only if all stars open store and no filtering; adding a "feedback to developer for low stars" branch would violate policy.
- Store rating prompt frequency can annoy users/retention; must be gated.
- Official in-app review API can show nothing due quota; not testable on emulator/device normally; custom popup is more predictable but adds `url_launcher` dependency and native store intent handling.
- Schema bump v5 impacts all profile save/migration tests; bundle with other profile changes (e.g. hearts started flag, hint inventory) to bump once.
- Android package id and iOS app id must be final; wrong URL opens wrong listing/404.
- `url_launcher` adds Android `<queries>` needs (market/https) and plugin build; emulator build currently has Gradle cache issue.

## 9. Open questions

- Custom 5-star popup (recommended) or official in-app review flow? Recommendation: custom popup + store listing; use official only as fallback if you dislike custom.
- When exactly: right after level 16 chest/reward on Level Complete, or when returning Home? Recommendation: after level 16 completion interactions finish and before leaving to next level (if no interstitial shows); if interstitial shows, after it.
- Repeat rules: after "Later", when to ask again (3 days? 7 days? after 5 levels?) and maximum times? Recommendation: first at 16, later after 7 days + 5 levels, max 3 total, never after "Never ask again".
- Should Settings "Rate" row open the store listing directly or be removed? Recommendation: open store listing directly.
- Reset progress should clear rate prompt history or keep "Never ask again"? Recommendation: keep `never`/count (don't spam a user who declined), reset nothing except maybe lastShown.
- iOS app id/URL: needed later; until then hide/open Play Store only on Android and use placeholder on iOS? Recommendation: configure both ids before enabling popup.
