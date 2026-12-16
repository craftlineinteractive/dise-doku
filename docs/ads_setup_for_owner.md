# AdMob setup for the owner

Follow these steps in order. Never commit real AdMob App IDs or ad unit IDs.

## 1. Create the AdMob account and payment profile

1. Sign in at https://admob.google.com with the company Google account.
2. Complete **Payments** -> payment profile and add a payment method and tax
   information. Ads do not earn money until this is done.
3. Accept the AdMob terms.

## 2. Add the Android app

1. **Apps** -> **Add app** -> **Android** -> **No, it is not listed on a
   supported app store** (until it is published).
2. App name: `DiceDoku`. Package name: `com.craftlineinteractive.disedoku`.
3. Copy the **App ID** (`ca-app-pub-...~...`). This is not an ad unit ID.

## 3. Add the iOS app

1. **Apps** -> **Add app** -> **iOS** -> not listed yet.
2. App name: `DiceDoku`. Bundle ID: `com.craftlineinteractive.disedoku`.
3. Copy its **App ID**.

## 4. Create three ad units per platform

In each app: **Ad units** -> **Add ad unit**. Create one of each:

| Format | Suggested name | Used for |
|--------|----------------|----------|
| Banner (anchored adaptive) | `DiceDoku banner` | Bottom persistent banner |
| Interstitial | `DiceDoku interstitial` | Only when leaving Level Complete |
| Rewarded | `DiceDoku rewarded` | Hint, booster +1, heart +1, +3 moves |

For the rewarded unit set the reward amount to `1` and the reward item to
`reward` (the app checks `onUserEarnedReward`, not the amount).

Copy the six ad unit IDs (`ca-app-pub-.../...`).

## 5. Where the IDs go (never in git)

The committed manifest and plist contain Google's sample App IDs so debug
builds run with no setup. Real IDs go in local, git-ignored files or
`--dart-define`.

### Android App ID

`android/local.properties` is already git-ignored. Add:

```properties
admobAppId=ca-app-pub-<your-android-app-id>~<suffix>
```

`android/app/build.gradle.kts` reads it and feeds the manifest placeholder
`admobAppId`. If the property is missing, the sample App ID is used.

### iOS App ID and ATT text

Create `ios/Flutter/AdMob.local.xcconfig` (git-ignored) with:

```
ADMOB_APP_ID=ca-app-pub-<your-ios-app-id>~<suffix>
```

It is included after `Generated.xcconfig` by Debug/Release/Profile. If the
file or variable is missing, the sample App ID is used. Info.plist uses
`$(ADMOB_APP_ID)` for `GADApplicationIdentifier`.

### Ad unit IDs at build/run time

Pass them as `--dart-define` for `ADS_MODE=live` (release builds default to
live):

```
flutter build apk --release \
  --dart-define=ADS_MODE=live \
  --dart-define=ADMOB_ANDROID_BANNER=ca-app-pub-.../... \
  --dart-define=ADMOB_ANDROID_INTERSTITIAL=ca-app-pub-.../... \
  --dart-define=ADMOB_ANDROID_REWARDED=ca-app-pub-.../...

flutter build ipa --release \
  --dart-define=ADS_MODE=live \
  --dart-define=ADMOB_IOS_BANNER=ca-app-pub-.../... \
  --dart-define=ADMOB_IOS_INTERSTITIAL=ca-app-pub-.../... \
  --dart-define=ADMOB_IOS_REWARDED=ca-app-pub-.../...
```

If a live ID is missing, that ad type logs one warning and stays unavailable.
The app never falls back to sample IDs in live mode and never crashes.

For a release APK with Google sample ads for phone testing:

```
flutter build apk --release --dart-define=ADS_MODE=test
```

## 6. app-ads.txt

1. Put the developer website URL in both store listings (Play Console and
   App Store Connect). The website must be on the same root domain as the
   developer email domain shown in the store.
2. Host `https://<your-domain>/app-ads.txt` as plain text. Copy the exact
   `google.com, pub-<your publisher ID>, DIRECT, f08c47fec0942fa0` line from
   AdMob: **Apps** -> **app-ads.txt** (publisher ID is in the AdMob account
   settings).
3. Wait for AdMob to verify it (can take 24 hours).

## 7. GDPR / US state messages

In AdMob: **Privacy & messaging** -> **GDPR** (and **US states**):

1. Create a message for each region you serve (EEA/UK/Switzerland GDPR; US
   state privacy laws).
2. Select the apps and the ad formats, keep **Privacy options** enabled if
   you want the Settings row, and publish the message.
3. The IDFA/ATT message is optional for iOS; if used, create an IDFA message
   in the same page. The app calls UMP first and then Apple's ATT prompt.
4. Check the text and the consent choices on a test device in each region
   (`ConsentDebugSettings` / emulator region). Do not use a live device
   without test mode for consent testing.

## 8. Test devices

- Android emulators and iOS simulators are test devices automatically.
- For a real phone, run the app once with sample ads and read the hashed
  device ID from Logcat / Xcode console. Put the comma-separated IDs in
  `--dart-define=ADMOB_TEST_DEVICES=ID1,ID2` (also used by UMP debug settings).
- Or add the device under **AdMob -> Settings -> Test devices**.
- Sample IDs show a **Test Ad / Test mode** label. Never tap your own live
  ads.

## 9. Store forms: ads declarations

### Google Play Console

- **Contains ads**: Yes (after you enable AdMob in the shipped build).
- **Data safety**: declare that the app collects and shares data for
  Advertising / Analytics as required by the Google Mobile Ads SDK. At the
  time of writing, the AdMob Play data disclosure guide lists:
  - Data collected: **Device or other IDs** (advertising ID), **App
    interactions** (ad impressions/clicks), **Diagnostics** (crash logs,
    performance), **Location** (approximate, for ads) — collect and share
    for Advertising/Marketing and Analytics/Analytics.
  - Data is encrypted in transit and users cannot request deletion of data
    already shared with ad partners (check the current guide and your
    choices).
  - **Ads**: Yes, contains ads.
  - **Target audience / Content**: complete the content rating
    questionnaire (game is rated 3+ / Everyone) and decide the
    **Families / COPPA** question. The app currently sends
    `AgeRestrictedTreatment.unspecified`; if you target children, change
    this setting and the store declarations together.
- **App access**: no login is required.
- **Advertising ID**: the SDK declares `com.google.android.gms.permission.AD_ID`.

### App Store Connect (privacy)

- **App Privacy**: declare **Identifiers -> Device ID (IDFA)** used for
  Third-Party Advertising and Tracking (if ATT is allowed), plus
  **Usage Data -> Advertising Data**, **Product Interaction** and
  **Diagnostics** as listed in Google's App Store data disclosure guide.
  Mark data as used for Third-Party Advertising, Analytics, and tracking
  where applicable.
- **App Tracking Transparency**: `NSUserTrackingUsageDescription` in
  Info.plist explains why the IDFA is requested.
- **Age rating**: complete the questionnaire; the game content is 3+.
  Decide the Kids Category / Families question with your legal advisor.

## 10. Final checks before release

- Build release with live IDs on a test device and confirm test ads show
  (`ADMOB_TEST_DEVICES` includes the device) before turning off test devices.
- Confirm no sample IDs and no real IDs are committed: `git grep "ca-app-pub"`
  must show only the sample App IDs in manifest/plist and sample ad IDs in
  `lib/core/ads/ads_mode.dart`.
