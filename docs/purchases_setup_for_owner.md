# In-app purchases setup for the owner

The app ships with six product IDs. They must match the stores exactly:

| Product ID | Type | Reward |
|------------|------|--------|
| `remove_ads` | Non-consumable | Removes banner and interstitial ads |
| `coins_500` | Consumable | +500 coins |
| `coins_1500` | Consumable | +1,500 coins (Best value badge) |
| `coins_4000` | Consumable | +4,000 coins |
| `booster_bundle` | Consumable | +3 Undo, +2 Clear Decoys, +2 Reveal |
| `unlimited_hearts_24h` | Consumable | Unlimited hearts for 24 hours |

Never commit real store credentials, App IDs or product secrets.

## 1. Google Play Console

1. Create or open the DiceDoku app in Google Play Console. Package name:
   `com.craftlineinteractive.disedoku`.
2. **Setup -> Payments profile**: create a merchant account and link it. This
   needs your bank account and tax details (see below).
3. **Monetize -> Products -> In-app products**: create each product with the
   exact ID from the table. Set a name, description and a local price. Mark
   `remove_ads` as a non-consumable one-time product; the other five are
   consumables. **Activate** every product after saving; inactive products do
   not load.
4. **Setup -> License testing**: add your Google account (and testers) as
   license testers. Test purchases are free and renew/cancel automatically.
5. **Testing -> Internal testing**: create a release, upload an app bundle or
   APK and add your tester account. Billing only works for an app installed
   from Play (internal testing is enough). Sideloaded APKs cannot buy products.
6. Install from the internal testing link on the phone, open the shop, and buy
   every product once with the license tester account. Test restore after
   uninstalling and reinstalling from the same tester account.

## 2. App Store Connect

1. Sign the **Paid Applications Agreement** in App Store Connect -> Business.
   In-app purchases do not work without an active agreement.
2. Create the app with bundle ID `com.craftlineinteractive.disedoku`.
3. **Features -> In-App Purchases**: create the same six product IDs. Use
   consumable for five of them and non-consumable for `remove_ads`. Give each a
   localized display name, description and price, and add the review screenshot
   if asked. They must be "Ready to Submit" or approved.
4. **Users and Access -> Sandbox -> Testers**: add sandbox testers (use an email
   not already an Apple ID). On the test device sign in to the sandbox account
   in Settings -> App Store -> Sandbox Account, not in the real account.
5. In Xcode open `ios/Runner.xcworkspace`, select the Runner target ->
   **Signing & Capabilities -> + Capability -> In-App Purchase**. This cannot be
   done from Windows; it must be checked on a Mac.
6. Optional local testing: in Xcode **File -> New -> File -> StoreKit
   Configuration File**, add the six products, and select it in the scheme's
   Run -> Options -> StoreKit Configuration. This tests purchases without App
   Store Connect.
7. Build and run on a device or simulator with a sandbox tester. Restore is
   required by App Store review and is available in Settings and Shop.

## 3. Tax and bank details

- Google Play: complete the payments profile, tax information and bank account
  in Play Console. Google handles VAT/GST in supported regions; add tax
  settings under **Setup -> Payments profile**.
- App Store Connect: **Business -> Agreements, Tax, and Banking**. Fill in paid
  applications agreement, tax forms (US tax form W-9/W-8BEN as applicable) and
  bank details. Products cannot be sold until all three are active.

## 4. Refunds and chargebacks

- The stores process refunds. Google Play refunds can be requested by the buyer
  or granted in Play Console; Apple handles refunds through Report a Problem.
- This app validates receipts locally and does not run a server. A refund or
  chargeback is **not** detected while offline and is not revoked automatically.
  Consumables already granted should be treated as spent. For strict refund
  handling add a server validator and pull entitlements from it.
- After a refund of `remove_ads`, the next store restore/entitlement check
  should remove the benefit only if you add server-backed entitlement sync.
  Until then, removing ads stays local to the profile.
- An unacknowledged Android purchase is refunded by Google after about 3 days.
  The app acknowledges/consumes only after the grant is saved to disk.

## 5. Store privacy answers for purchases

For both stores' privacy/data-safety forms:

- Purchases: the app collects purchase history (product ID, purchase token or
  receipt, transaction time) to deliver digital content and restore
  non-consumables.
- Payment information (card or bank details) is collected by Google Play / the
  App Store, not by the app; mark it as not collected by the app.
- Data is encrypted in transit by the stores. The app stores purchase IDs and
  entitlements locally on the device.
- Data is not sold and is not used for advertising.
- Users can request deletion by resetting progress in Settings (local purchase
  history is cleared) or by contacting support; store purchase records remain
  with the store.
- The app has no account system. Non-consumable restore uses the store account.
- Do not declare "no purchases" or "no purchase history"; both stores will
  reject that answer for an app with in-app purchases.

## 6. Local test IDs and builds

- Debug builds default to `PURCHASE_MODE=fake`; no store account is needed.
  The fake store and `/dev/purchase-lab` can simulate every outcome.
- Real store mode: `--dart-define=PURCHASE_MODE=store`. In debug it talks to the
  platform store with the real product IDs above.
- Release builds always use store mode. The fake store can never run in release.
- There are no real IDs hard-coded in the repo. Product IDs are public and live
  in `lib/core/purchases/product_catalog.dart`.
