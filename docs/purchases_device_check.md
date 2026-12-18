# In-app purchases device check

Date: 2026-12-18. Device: `emulator-5554` (sdk gphone64 x86_64, Android 16,
API 36). Debug default is `PURCHASE_MODE=fake`; release always uses store mode.
No emulator display size, density or orientation was changed.

## Platform checks (Android)

- `android/app/build.gradle.kts`: `compileSdk = maxOf(flutter.compileSdkVersion, 36)`,
  `minSdk = maxOf(flutter.minSdkVersion, 24)`, `targetSdk = flutter.targetSdkVersion`,
  Java/Kotlin target 17.
- `in_app_purchase 3.3.2` resolves `in_app_purchase_android 0.5.5`,
  `in_app_purchase_storekit 0.4.17+1` and `in_app_purchase_platform_interface 1.4.1`.
  No separate Play Billing dependency was added.
- The merged release manifest
  (`build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml`)
  contains `<uses-permission android:name="com.android.vending.BILLING" />`,
  supplied by the Android plugin.
- `android/gradle.properties` was restored after the release build; `git diff`
  for it is empty.

## Integration tests on the emulator

Commands (from the project root; Git Bash needs `MSYS_NO_PATHCONV=1` so
`/home` is not rewritten):

```
MSYS_NO_PATHCONV=1 flutter test integration_test/purchases_flow_test.dart \
  -d emulator-5554 --dart-define=INITIAL_ROUTE=/home \
  --dart-define=PURCHASE_MODE=fake --plain-name "fake"

MSYS_NO_PATHCONV=1 flutter test integration_test/purchases_flow_test.dart \
  -d emulator-5554 --dart-define=INITIAL_ROUTE=/home \
  --dart-define=PURCHASE_MODE=store --plain-name "smoke"
```

- **Fake flows: passed (6 tests).** All six flows passed on `emulator-5554`:
  - `fake a`: buy `coins_500`, see the reward dialog, restart keeps one grant
    (+500 coins once).
  - `fake b`: buy `remove_ads`; the banner collapses and the Home `No ads`
    button disappears.
  - `fake c`: buy `unlimited_hearts_24h`; a loss costs no heart and shows the
    unlimited state.
  - `fake d`: queued purchase delivered at next startup grants exactly once.
  - `fake e`: duplicate delivery grants once and completes both records.
  - `fake f`: cancel and error give no grant and no reward.
- **Real-store smoke: passed (1 test).** Exact log from the store-mode run on
  the emulator:
  - `REAL_STORE_SMOKE mode=store available=false unavailable=true products= notFound= reason=Store is not available`

  Store mode used the real `in_app_purchase` gateway. The emulator has no
  Google Play account or Play-installed app, so the store reported unavailable.
  The test only asserts store mode and records this honest result. A real
  purchase cannot be checked on a sideloaded debug APK.

## Release APK checks

| Build | Command | Size | Result |
|-------|---------|------|--------|
| Ads baseline (live, no ad IDs) | `flutter build apk --release` | 68,274,413 bytes (65.1 MiB) | reference |
| Purchases release, store mode | `flutter build apk --release --dart-define=PURCHASE_MODE=store` | 69,161,432 bytes (65.9 MiB) | installs, starts, no crash |

APK size change: **+887,019 bytes (+0.85 MiB)** over the ads release baseline.
Against the pre-ads release (61,076,573 bytes) the total is +8,084,859 bytes
(+7.7 MiB), which includes this change.

Release store-mode APK:

- Installed with `adb -s emulator-5554 install -r build/app/outputs/flutter-apk/app-release.apk`.
- Launched `com.craftlineinteractive.disedoku/.MainActivity`; process stayed
  alive after 4 s (`PID=10907`). `ActivityTaskManager` logged
  `Displayed com.craftlineinteractive.disedoku/.MainActivity for user 0: +2s700ms`.
- Logcat showed no `FATAL EXCEPTION` or `AndroidRuntime` crash. No new R8 keep
  rule was needed for purchases.

## Fake-store screenshots

All screenshots are in `docs/reference/`. They were captured on
`emulator-5554` in debug fake mode with a temporary integration driver (PNG
bytes read back from `IntegrationTestWidgetsFlutterBinding.takeScreenshot`; the
driver was deleted afterwards). Display size, density and orientation were not
changed.

- `purchases_shop_coins.png` — Coins tab with three coin packs, store price
  labels `$0.99`, `$2.99`, `$5.99`, `BEST VALUE` badge, `Restore purchases` and
  the fake banner.
- `purchases_shop_boosters.png` — Boosters tab with the Booster bundle at
  `$1.99` and its `+3 Undo, +2 Clear Decoys, +2 Reveal` reward.
- `purchases_shop_special.png` — Special tab before purchase: Remove ads
  `$3.99` and Unlimited hearts `$2.99`.
- `purchases_reward_dialog.png` — `Purchase complete` +`+500 coins` dialog after
  a fake `coins_500` purchase; the wallet shows 600.
- `purchases_home_before_remove_ads.png` — Home with the `No ads` button and
  the fake `Banner ad` at the bottom.
- `purchases_home_after_remove_ads.png` — Home after `remove_ads`: the `No ads`
  button is gone and the banner has collapsed; Rewarded ads stay available.
- `purchases_store_unavailable.png` — Shop with the `Store not available`
  panel and `Retry` button after the fake store is made unavailable.
- `purchases_pending.png` — Special tab with Remove ads `Owned` and Unlimited
  hearts `Waiting for payment` while a fake pending record is open; nothing is
  granted.
- `purchases_lab.png` — `/dev/purchase-lab` in fake mode: mode/status line,
  product picker, six products with fake prices, every fake outcome, pending
  seconds, `Deliver at next startup`, reset buttons and the purchase JSON below
  the fold.

These screenshots show fake price labels only; real store prices come from the
store at runtime.

## iOS instructions (not buildable on Windows)

No iOS build, Xcode capability or StoreKit test could run on this Windows
machine. On a Mac:

1. Open `ios/Runner.xcworkspace`, select Runner, open
   **Signing & Capabilities**, add **+ Capability -> In-App Purchase** (the
   project does not include this capability from Windows).
2. In App Store Connect, sign the Paid Applications Agreement, create the six
   product IDs from `docs/purchases_setup_for_owner.md` (five consumables and
   `remove_ads` non-consumable), and add sandbox testers.
3. Build and run on a device or simulator with a sandbox tester. Buy each
   product, check restore for `remove_ads`, and confirm consumables are
   finished only after the grant is saved.
4. Verify restore after reinstalling and that the app uses StoreKit 2 by
   default (`in_app_purchase_storekit 0.4.17+1`).

## Limits and not verified

- Real store purchases, restore from the store, consume/acknowledge and refunds
  were not tested. The emulator smoke reported the store unavailable because
  the app is sideloaded and has no Play account. Use Play internal testing with
  a license tester and an App Store sandbox tester for real checks.
- iOS build, In-App Purchase capability and StoreKit behavior are not verified
  on Windows.
- Receipt validation is local only (`LocalReceiptValidator`); there is no server
  validator, so rooted/jailbroken devices can bypass checks and refunds are not
  revoked automatically. Consumables need a server for cross-device restore.
- The debug fake store and `/dev/purchase-lab` are not available in release
  builds.
