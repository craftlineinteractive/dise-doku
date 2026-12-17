# Ads device check

Date: 2026-12-17. Device: `emulator-5554` (sdk gphone64 x86_64, Android 16,
API 36, Google Play services present, network available). Debug default is
test mode; release default is live mode.

## Integration tests on the emulator

Commands:

```
flutter test integration_test/ads_flow_test.dart -d emulator-5554 \
  --dart-define=INITIAL_ROUTE=/home --plain-name "fake"

flutter test integration_test/ads_flow_test.dart -d emulator-5554 \
  --dart-define=INITIAL_ROUTE=/home --plain-name "smoke"
```

- **Fake flow: passed (1 test).** On level 13 the Lose dialog offered
  `+3 moves · Watch ad`. Tapping it set `movesLeft` to 3, returned the game to
  `playing`, refunded the heart once (4 -> 5), and saved one
  `extra-moves-13-...` grant. After killing and re-pumping the app, the level
  restored `movesLeft 3`, `bonusMoves 3` and `extraMovesUsed true`; the heart
  stayed at 5.
- **Real-SDK test-mode smoke: passed (1 test).** Output:
  - `REAL_SDK_SMOKE initialized=true adsAllowed=true rewardedId=ca-app-pub-3940256099942544/5224354917 interstitialId=ca-app-pub-3940256099942544/1033173712`
  - `REAL_SDK_SMOKE interstitial=loaded rewarded=loaded`
  - One `AdaptiveBannerView` on Home and the same one view after moving to
    `/game/1`.
  - `bannerSize` was non-null (adaptive size returned by the SDK).
  - Cold start on the emulator took longer than the 2 s startup step budget:
    the log showed `Ads init failed: TimeoutException after 0:00:02.000000:
    Future not completed`, then the documented single retry on resume
    initialized the SDK (`initialized=true`).

## Test-mode screenshots (real SDK, Google sample IDs)

All screenshots are in `docs/reference/`:

- `ads_home.png` — Home with one `AdMob Adaptive Banner` test ad at the bottom.
- `ads_game.png` — Level 13 with the same single banner.
- `ads_lose.png` — Lose dialog on level 13 showing `Retry · 1 heart` and
  `+3 moves · Watch ad`; banner still visible below the dialog.
- `ads_interstitial.png` — sample interstitial test ad shown full screen.
- `ads_rewarded.png` — sample rewarded test ad on screen (Google Play install
  test creative with `Test Ad` label).
- `ads_release_test.png` — release APK built with `--dart-define=ADS_MODE=test`,
  showing the test banner after install.
- `ads_live_no_ids.png` — release APK built with no ad IDs (live mode); no ad
  is shown.

Consent form: no UMP form appeared on this emulator because its region does
not require one. The Privacy settings row and the form request are covered by
widget tests; the form itself still needs one manual check in an EEA/UK
region or with a debug geography override.

## Release APK checks

| Build | Command | Size | Result |
|-------|---------|------|--------|
| Pre-ads baseline (`app-release.apk`, 2026-12-15) | before this change | 61,076,573 bytes (58.3 MiB) | reference |
| Live, no ad IDs | `flutter build apk --release` | 68,274,413 bytes (65.1 MiB) | installs, starts, no crash |
| Test mode for phone check | `flutter build apk --release --dart-define=ADS_MODE=test` | 68,274,413 bytes (65.1 MiB) | installs, starts, sample banner loads |

APK size change: **+7,197,840 bytes (+6.9 MiB)** over the pre-ads release.

Live APK without ad IDs:

- Launched `com.craftlineinteractive.disedoku/.MainActivity`; process stayed
  alive (`PID=7209`) and logcat showed no `FATAL EXCEPTION`.
- Logcat showed one warning per ad type,
  `Ads: live banner ad unit ID is missing; that ad type is unavailable.`
  (and the same for interstitial and rewarded), plus
  `Rewarded ad unavailable: no ad unit ID`.
- No sample ad unit ID was used in live mode; no banner appeared.

Test-mode release APK for phone testing:
`build/app/outputs/flutter-apk/disedoku-test-ads-release.apk`
(also built with sample IDs only; safe to install on a phone).

First release build failed at startup in `WorkManagerInitializer` because R8
removed the reflective `WorkDatabase_Impl` constructor. Added
`android/app/proguard-rules.pro` and wired it into the release build type;
both release APKs above start cleanly after that fix.

## Not verified

- iOS build, iOS ATT prompt and iOS ads: no Mac in this environment.
- Real AdMob IDs and real fill: must be supplied locally and checked on a
  device with the owner's AdMob account.
- UMP consent form appearance: region does not show it on this emulator.
- Store forms (Families/COPPA, Data safety, ads declaration): owner decision.
