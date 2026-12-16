# Ads plan (AdMob, consent, rewarded, banner, interstitial)

Status: implemented in Steps 0 to 6. Real ad unit IDs stay out of git.

## Packages and limits found in the installed packages

Installed with `flutter pub add`:

- `google_mobile_ads` 9.3.0
- `app_tracking_transparency` 2.0.7 (iOS ATT prompt; used after UMP on iOS)

Findings from `google_mobile_ads-9.3.0` (`pubspec.yaml`, `android/build.gradle`,
`lib/src/*`, `CHANGELOG.md`) and the official Flutter/Android/iOS AdMob docs:

| Item | Requirement in the installed version |
|------|---------------------------------------|
| Flutter | `>= 3.38.1` (plugin pubspec) |
| Dart | `>= 3.10.0 < 4.0.0` (plugin pubspec) |
| Android compileSdk | 36 (plugin `android/build.gradle`) |
| Android minSdk | 24 (plugin `android/build.gradle`; docs say 23+) |
| Android SDK | Play Services Ads 25.5.0, UMP 4.0.0 (via plugin 9.3.0) |
| Android repos | `google()` and `mavenCentral()` (already in `settings.gradle.kts`) |
| Android manifest | `<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="..."/>` inside `<application>`; missing it crashes with `Missing application ID` |
| AD_ID permission | Not added: advert SDK >= 20.4.0 declares it itself |
| iOS deployment target | 12.0+ per docs; project target is 13.0, plugin example uses 13.0; Xcode 16+ |
| iOS SDK | Google Mobile Ads 13.13.0, UMP 3.1.0 (via plugin 9.3.0) |
| iOS Info.plist | `GADApplicationIdentifier`, `SKAdNetworkItems` (Google list from official docs), `NSUserTrackingUsageDescription` for the ATT alert |
| `NSAdvertisingAttributionReportEndpoint` | Not required by the installed docs or the plugin for this app; not added |
| ATT helper | `app_tracking_transparency` is needed on iOS because UMP presents the IDFA explainer, then the app must call `ATTrackingManager.requestTrackingAuthorization`; the plugin has no Dart API for that call |
| Init | `MobileAds.instance.initialize()` returns after init or 30 s; call after consent |
| UMP | `ConsentInformation.instance.requestConsentInfoUpdate`, `ConsentForm.loadAndShowConsentFormIfRequired`, `ConsentInformation.instance.canRequestAds()`, `ConsentInformation.instance.getPrivacyOptionsRequirementStatus()`, `ConsentForm.showPrivacyOptionsForm` |
| Banner | `BannerAd(...)`, `AdWidget(ad: banner)`, `load()`, `dispose()`; one ad object mounted once |
| Banner size | The old `AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize` is deprecated in 9.3.0. The current equivalent is `AdSize.getLargeAnchoredAdaptiveBannerAdSize(width)` (50 to 150 dp, up to 20% of screen height). Used once at startup. |
| Banner refresh | The SDK respects the refresh rate set in the AdMob UI and refreshes only while the banner is visible; the SDK pauses refresh in the background itself. No custom reload timer is used. |
| Interstitial | `InterstitialAd.load`, `show()`, `FullScreenContentCallback`; one ad shows once; dispose in dismissed/failed callbacks |
| Rewarded | `RewardedAd.load`, `show(onUserEarnedReward: ...)`, `FullScreenContentCallback`; grant only in `onUserEarnedReward`; dispose after dismissal/failure |
| Request config | `RequestConfiguration(maxAdContentRating: 'G', ageRestrictedTreatment: AgeRestrictedTreatment.unspecified, testDeviceIds: [...])`; the old `tagForChildDirectedTreatment` / `tagForUnderAgeOfConsent` fields are deprecated, `unspecified` is their current equivalent |
| Test devices | `MobileAds.instance.updateRequestConfiguration(...)`; emulators are test devices already |
| UMP test devices | `ConsentRequestParameters(consentDebugSettings: ConsentDebugSettings(testIdentifiers: [...]))` |
| Sample App IDs | Android `ca-app-pub-3940256099942544~3347511713`, iOS `ca-app-pub-3940256099942544~1458002511` (from plugin example / official docs; safe committed defaults) |
| Sample ad IDs | Adaptive banner Android `.../9214589741`, iOS `.../2435281174`; interstitial Android `.../1033173712`, iOS `.../4411468910`; rewarded Android `.../5224354917`, iOS `.../1712485313` (official test-ads docs, read 2026-12) |

## Architecture

- `AdsMode`: `fake` (no SDK calls, old debug behaviour), `test` (real SDK,
  Google sample IDs), `live` (real IDs from `--dart-define`; a missing ID
  logs one warning and makes that ad type unavailable, never test IDs).
  Default: debug -> `test`, release -> `live`. Tests override to `fake`.
- `AdsGate` is the one truth: real ads need mode != fake, consent known and
  allowed, SDK initialized, and `!profile.adsRemoved`. Rewarded ads ignore
  `adsRemoved` but still need consent and init.
- `AdSdk` hides the plugin. `GoogleAdSdk` is the only non-banner file that
  imports `google_mobile_ads`. Everything above is tested with `FakeAdSdk`.
- Consent: `ConsentService` interface; `UmpConsentService` is the only file
  that calls UMP. iOS ATT runs after UMP (if the UMP flow completes) and
  before SDK init.
- Rewarded: `AdmobRewardedAdService` preloads one ad, reloads with backoff
  (2, 4, 8 ... 60 s), discards ads older than 55 min, grants only on
  `onUserEarnedReward`, suspends/resumes audio in every path (including
  exceptions), blocks double taps, waits at most 10 s with a cancellable
  loading overlay. True only on earned reward.
- Banner: `BannerHost` keeps one host above the navigator. In `fake` it keeps
  the old debug placeholder. In `test`/`live` it builds one
  `AdaptiveBannerView` with one `BannerAd`, with adaptive height computed once
  at startup and stored in `bannerSlotHeightProvider`, then creates it once
  and keeps it across routes. Failures retry with backoff; reserved height
  stays and shows a white box. It collapses to 0 when ads are not allowed or
  `adsRemoved` is true.
- Interstitial: pure `shouldShowInterstitial` (config in `ads_config.dart`),
  shown only when leaving Level Completed by Continue/Home/back, never if
  NoHeartsDialog is about to open. Not ready means navigate at once.
  Counters live in the profile (schema v2).
- Extra moves: engine `addMoves(state, 3)` restores play with 3 moves left,
  clears undo history, and `EconomyService.refundExtraMovesHeart` refunds one
  heart once with grant id `extra-moves-<level>-<attemptId>`.

## ASCII flows

### Startup: consent -> init -> preload

```
main() -> bootstrap() -> runApp(splash)
  |
  +-- first frame (not awaited by splash)
        |
        v
  AdsStartup.start()
        |
        v
  mode == fake? --yes--> done (no SDK calls)
        | no
        v
  consent.gather() [UMP request + form; max 2 s wait]
        |
        +-- timeout/error --> ads off; retry once on next resume
        v
  iOS only: ATT request (after UMP)
        |
        v
  canRequestAds? --no--> ads off (no init)
        | yes
        v
  sdk.initialize() + apply RequestConfiguration [max 2 s]
        |
        +-- fail --> ads off; retry once on next resume
        v
  sdk.adaptiveBannerSize(screen width) -> bannerSlotHeightProvider
        |
        v
  rewarded.preload(); interstitial.preload()
```

### Rewarded flow

```
player taps "Watch ad" (hint / booster / heart / +3 moves)
  |
  v
showRewarded(placement)
  |
  +-- fake mode --> true (old debug behaviour)
  +-- busy (double tap) --> false
  +-- gate: consent + init + id present? --no--> false
  |
  v
audio.suspend(); loading overlay if not ready (max 10 s, cancel -> false)
  |
  v
ad ready? --no--> false
  |
  v
show(); earned = false
  |
  +-- onUserEarnedReward --> earned = true (at most once)
  +-- dismissed/failed --> complete once
  |
  v
dispose ad; audio.resume(); schedule reload with backoff
  |
  v
return earned  --> caller grants reward only when true, else "Ad not available, try again later"
```

### Interstitial decision (leaving Level Completed)

```
Continue / Home / back on Level Completed
  |
  +-- Continue and no heart for next level? --> open NoHeartsDialog, no ad
  |
  v
shouldShowInterstitial(...)
  ads allowed? level >= 5? completedSince >= 3?
  >= 180 s since last interstitial AND last rewarded end?
  >= 300 s since install? today count < 8 (local date)? ad ready?
  |
  +-- no --> navigate immediately (preload stays/continues)
  v yes
record counters (lastInterstitialUtc, +1 today, completedSince = 0)
audio.suspend(); show(); on dismiss/failure audio.resume()
  |
  v
navigate exactly once (guard flag)
```

### Banner lifecycle

```
BannerHost (one, in MaterialApp.router builder, above navigator)
  |
  +-- mode == fake --> debug placeholder (60 px), hidden on splash
  +-- hidden on /splash or ads not allowed or adsRemoved --> height 0
  |
  v
allowed: height = adaptive height from startup (once), white box
  |
  v
create BannerAd once -> load()
  +-- loaded --> AdWidget inside reserved box
  +-- failed --> white box, retry with backoff, same height
  |              (the SDK refreshes it once loaded)
  |
  +-- adsRemoved or host disposed --> dispose ad
```

## File list

Created:

- `lib/core/ads/ads_mode.dart`
- `lib/core/ads/ads_config.dart`
- `lib/core/ads/consent_service.dart`
- `lib/core/ads/umps_consent_service.dart`
- `lib/core/ads/ads_gate.dart`
- `lib/core/ads/ad_sdk.dart`
- `lib/core/ads/google_ad_sdk.dart`
- `lib/core/ads/rewarded_ad_service.dart`
- `lib/core/ads/admob_rewarded_ad_service.dart`
- `lib/core/ads/interstitial_ad_service.dart`
- `lib/core/ads/interstitial_policy.dart`
- `lib/core/ads/ad_retry.dart`
- `lib/core/ads/ads_providers.dart`
- `lib/shared_widgets/ads/adaptive_banner_view.dart`
- `lib/features/settings/presentation/widgets/privacy_options_row.dart`
- `test/ads/*` (fakes and tests)
- `integration_test/ads_flow_test.dart`
- `docs/ads_plan.md`, `docs/ads_setup_for_owner.md`

Changed:

- `pubspec.yaml`, `pubspec.lock`
- `lib/shared_widgets/ads/banner_host.dart`, `banner_slot.dart`
- `lib/main.dart`, `lib/app/bootstrap.dart`
- `lib/core/ads/rewarded_ad_seam.dart` (replaced by `rewarded_ad_service.dart`)
- Android manifest, Gradle property files, iOS Info.plist and xcconfig
- Settings, game page, completed page, dialogs, engine, economy, hearts,
  profile and l10n files as listed in the final report.

## Decisions (not fully fixed by the request)

- Adaptive API: the installed 9.3.0 marks
  `AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize` deprecated, so
  the app uses `AdSize.getLargeAnchoredAdaptiveBannerAdSize` (same anchored
  adaptive banner, current API).
- `tagForChildDirectedTreatment` and `tagForUnderAgeOfConsent` are deprecated
  in 9.3.0; `AgeRestrictedTreatment.unspecified` expresses both as
  unspecified. `maxAdContentRating` is `G`.
- The owner must still decide the Families/COPPA and age-rating answers in
  Play Console and App Store Connect (see setup doc).
- In `AdsMode.fake`, rewarded returns true at once (old debug behaviour) and
  the banner shows the old debug placeholder; no SDK is touched.
- Test mode uses Google's current adaptive-banner sample IDs, not the old
  fixed-banner sample IDs.
- "Since the last rewarded ad ended" uses the in-memory end time of the
  rewarded service; it resets when the process restarts.
- Interstitial counters reset `completedSinceInterstitial` when an
  interstitial is shown. Wins increment it through `EconomyService`.
