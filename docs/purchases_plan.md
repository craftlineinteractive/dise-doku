# In-app purchases plan

Scope: replace the mock shop with real in-app purchases through the official
`in_app_purchase` plugin, add a debug-only fake store and connect every product
to a reward. Board, rules, levels, ads logic, sounds, lottie and existing
translations stay unchanged.

## Package facts (read from the installed source)

Installed by `flutter pub add in_app_purchase`: `in_app_purchase 3.3.2`,
`in_app_purchase_android 0.5.5`, `in_app_purchase_storekit 0.4.17+1`,
`in_app_purchase_platform_interface 1.4.1`.

- `InAppPurchase.instance`: single entry point. `purchaseStream` is a broadcast
  stream that never closes. It emits for a purchase started in the app, a
  purchase started in the store, a restore, and any unfinished transaction left
  from an earlier run (delivered at the start of the next session). The stream
  must be subscribed as early as possible.
- `queryProductDetails(ids)` returns `productDetails`, `notFoundIDs` and an
  optional `IAPError`. `notFoundIDs` means those IDs are not configured or not
  available in that storefront.
- `buyConsumable(purchaseParam:, autoConsume: true)`: returns whether the store
  flow started, not the result. On Android, `autoConsume: true` adds the product
  ID to a consume list and consumes it on the purchase update **before** the
  update reaches the stream. With `autoConsume: false` the app consumes later.
  On iOS `buyConsumable` asserts `autoConsume == true` (StoreKit has no consume;
  `completePurchase` finishes the transaction).
- `buyNonConsumable(purchaseParam:)`: same start-result bool. There is no
  runtime way to know if a product is consumable; the app's catalog decides.
- `completePurchase(details)`: Android acknowledges the purchase (if not
  acknowledged yet) and returns `ok`; it does **not** consume. Consumables need
  `InAppPurchaseAndroidPlatformAddition.consumePurchase(details)`. iOS finishes
  the transaction (StoreKit 2 `SK2Transaction.finish`, or StoreKit 1
  `finishTransaction`). Android refunds an unacknowledged purchase after about
  3 days. iOS keeps unfinished transactions in the queue: they are re-delivered
  at every launch and block another purchase of the same ID.
- `restorePurchases()`: Android queries current in-app and subscription
  purchases; iOS restores StoreKit transactions. Restored items arrive as
  `PurchaseStatus.restored` on `purchaseStream`. Consumed consumables are not
  restored. An empty restore on StoreKit 1 emits an empty list.
- `PurchaseStatus`: `pending`, `purchased`, `restored`, `error`, `canceled`.
  Pending purchases must not be completed (`completePurchase` on pending
  throws).
- `PurchaseDetails`: `productID`, `purchaseID` (order ID on Android, transaction
  ID on iOS), `transactionDate` (milliseconds since epoch as a string),
  `verificationData` (`localVerificationData`, `serverVerificationData`,
  `source`: `google_play` or `app_store`), `pendingCompletePurchase`
  (Google: not acknowledged; AppStore: status != pending; SK2: purchased only).
- StoreKit 2 is the default on iOS. StoreKit 1 can be enabled before platform
  registration.
- Android build facts: the Android plugin uses Google Play Billing Library
  9.1.0, compiles with Java 17, and raises the plugin minimum to SDK 23 (Flutter
  itself requires 24); the BILLING permission comes from the plugin manifest.
  The README warns not to add another Billing Library dependency to the app.
- Product data: `ProductDetails.price` is the localized store price string,
  `rawPrice` is the number, with `currencyCode` and `currencySymbol`.
- README limits: client-only receipt checks can be bypassed on rooted or
  jailbroken devices; consumables need your own server to restore across
  devices.

## Decisions

- **Modes**: `PurchaseMode.fake` (default in debug), `PurchaseMode.store`
  (default in release). `--dart-define=PURCHASE_MODE=fake|store` overrides in
  debug. Release builds can never run fake mode: an assert plus a runtime guard
  select store mode.
- **Prices**: never hard-coded in widgets. The gateway returns `StoreProduct`
  with the store price label. The fake gateway returns clearly fake `$0.99`
  style labels.
- **Product catalog**: one const list in `lib/core/purchases/product_catalog.dart`
  with IDs, kinds, tabs, reward data and l10n keys. Defaults are the numbers in
  the task table and are documented below.
- **Consumables on Android**: `autoConsume: false` and consume only after the
  grant is flushed. On iOS `autoConsume: true` is required by the plugin;
  the transaction is finished by `completePurchase` only after the flush.
- **Validation**: `LocalReceiptValidator` checks the product ID is known and has
  non-empty verification data. A marked hook is left for a server validator.
  This is not tamper-proof.
- **Ordering**: grant in one atomic profile update that also records the
  purchase ID, flush to disk, then complete/consume. A duplicate delivery skips
  the grant and still completes. A failed save does not complete.
- **Pending**: mark the product pending, grant nothing, do not complete.
- **Errors/cancel**: user cancel is silent; real errors show one toast. Nothing
  is granted.
- **Unknown product ID**: log it, complete it, grant nothing.
- **Buy lock**: one purchase flow at a time, guarded by a timeout; double taps
  are ignored; a `false` start result toasts and clears the lock.
- **Restore**: non-consumables come back (`remove_ads` -> `adsRemoved`), coins
  and other consumables never restore. An empty restore shows "Nothing to
  restore". Settings and Shop both expose restore.
- **Unlimited hearts**: `unlimitedUntilUtc = max(now, current)
  + 24 hours` (stacking). While unlimited the heart timer is frozen; a clock
  rollback never extends it. Existing `HeartRules.sync(state, now)` handles
  expiry.
- **Remove ads**: `adsRemoved` stays the flag `AdsGate` reads. It mirrors into
  `entitlements.removeAds`. Banner collapses at once and interstitials stop;
  rewarded ads remain available.
- **Profile schema 3**: adds `processedPurchaseIds` (last 200 items with id,
  productId, UTC time), `entitlements {removeAds, owned}` and
  `stats.purchaseCount`. `hearts.unlimitedUntilUtc` is already persisted.

## Product table (defaults)

| ID | Kind | Tab | Reward |
|----|------|-----|--------|
| `remove_ads` | non-consumable | Special | `adsRemoved = true`; banner and interstitials stop |
| `coins_500` | consumable | Coins | +500 coins |
| `coins_1500` | consumable | Coins | +1,500 coins; "Best value" badge |
| `coins_4000` | consumable | Coins | +4,000 coins |
| `booster_bundle` | consumable | Boosters | +3 Undo, +2 Clear Decoys, +2 Reveal |
| `unlimited_hearts_24h` | consumable | Special | unlimited hearts for 24 hours, stacking |

## Flows

```
Startup listener
purchaseStream -> PurchaseRecord stream
  -> PurchaseService.start()
  -> for each record: pending/error/canceled/purchased/restored
       purchased|restored -> ReceiptValidator.verify
         fail -> log, no grant (still complete if platform asks)
         pass -> already in processedPurchaseIds?
                   yes -> complete only
                   no  -> ONE atomic profile update (reward + purchase id)
                          -> flushNow() to disk
                          -> complete / consume
                          -> outcome stream -> dialog / toast / jingle
```

```
Buy flow
tap product -> ShopController buying lock
  -> gateway.buy(spec) (false -> toast + unlock)
  -> store UI -> purchaseStream -> purchase handling above
  -> pending: product marked pending, button disabled
  -> canceled: unlock, no grant
  -> error: toast, complete if asked, no grant
  -> success: grant + flush + complete -> reward UI -> unlock
```

```
Restore flow
Restore button (Shop / Settings)
  -> gateway.restore() -> loading state
  -> store re-delivers non-consumables as Restored
  -> verify -> already processed? complete only : grant + flush + complete
  -> result: restored N items / nothing to restore / store unavailable
```

```
Pending at launch flow
previous run leaves an unfinished purchase
  -> next start, purchaseStream emits Pending then Purchased/Restored
  -> startup listener runs before the first frame work completes
  -> pending: no grant, no complete
  -> later success: grant once, flush, complete
```

## File list

Created under `lib/core/purchases/`: `purchase_mode.dart`,
`product_catalog.dart`, `purchase_models.dart`, `purchase_gateway.dart`,
`in_app_purchase_gateway.dart`, `fake_purchase_gateway.dart`,
`receipt_validator.dart`, `purchase_grant_service.dart`,
`purchase_service.dart`, `purchase_providers.dart`.

Shop: `application/shop_controller.dart`, updated page, cards and copy.
Settings / Home restore and remove-ads entry points.
Debug lab: `lib/features/dev_gallery/purchase_lab_page.dart`.

Profile: schema v3 fields and v2 -> v3 migration in
`lib/features/profile/domain/player_profile.dart` and
`profile_migrations.dart`. Hearts: timer freeze in
`lib/features/hearts/domain/heart_rules.dart`.

Docs: `docs/purchases_plan.md`, `docs/purchases_setup_for_owner.md`,
`docs/save_schema.md`, `docs/translation_status.md`.

Tests: `test/purchases/`, `integration_test/purchases_flow_test.dart`.

## Limits stated honestly

- Client-only validation can be bypassed on rooted or jailbroken devices.
- Refunds and chargebacks are not detected while offline; a server validator
  and server-side entitlement state are needed for that.
- iOS cannot be built or tested on this Windows machine.
- No real store product is configured in this repo; real IDs never go in git.
