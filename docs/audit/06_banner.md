# 06 — Banner too big

## 1. What I reported (shortened)

Measure. Log adaptive banner size the SDK returns, reserved height in `bannerSlotHeightProvider`, real rendered height of `BannerHost` in logical pixels and % of screen height on the emulator for home, game and level complete. Compare with expected anchored adaptive height for that width and with a standard 50 dp banner. Find why it looks too big: wrong AdSize type, extra padding, inset added twice, minimum height, 60 px vs 60 dp mix, container larger than ad, white box, reserved height staying large when ad not loaded. Report numbers.

## 2. Current behavior

- **Layout**: `main.dart:136-147` builder wraps the Navigator in a `Column`: `Expanded(child: Navigator)`, then `BannerHost(router)`. The banner is below the Navigator, so routes/dialogs/sheets do not cover it.
- **BannerHost** (`lib/shared_widgets/ads/banner_host.dart:44-67`): watches `bannerSlotHeightProvider`; hides only when disabled, path == `/splash`, or height ≤ 0. Renders `SafeArea(top:false, child: SizedBox(height: height, child: ColoredBox(color: white, child: ...)))`. `SafeArea` adds the bottom system inset **outside** the fixed `height`, so the route actually loses `height + bottomInset`.
- **Slot height** (`lib/shared_widgets/ads/banner_slot.dart:19-29`): 0 when not allowed; **60** in fake mode; live/test mode returns `adsRuntime.bannerSize?.height ?? 60`. Comment calls 60 "60 px old reserved height until startup calculation ends".
- **Adaptive size** (`lib/core/ads/ads_providers.dart:198-258`): `AdsStartup.start` gathers consent, initializes SDK, applies request settings, calls `sdk.adaptiveBannerSize(widthDp)` with timeout 2 s, then `onBannerSize(size)`; on error/timeout falls back to 60. `GoogleAdSdk.adaptiveBannerSize` (`google_ad_sdk.dart:34-39`) calls **`AdSize.getLargeAnchoredAdaptiveBannerAdSize(widthDp)`** and returns `AdSizeInfo(width,height)`.
- **AdaptiveBannerView** (`adaptive_banner_view.dart:30-60`): creates one banner after first frame; uses `runtimeSize` or fallback `AdSizeInfo(width: MediaQuery.sizeOf(context).width.round(), height: adsBannerHeightProvider)` (60 default, line 104). `ColoredBox` white is always behind; white remains while loading/error; Retry `AdRetry` 2–60 s.
- **Width**: emulator `wm size` 1440×3120, density 560 dpi → logical **411.4 × 891.4 dp**, DPR 3.5.
- Existing docs `docs/ads_device_check.md` and `progress.md`: bannerSize was non-null in a prior real-SDK smoke; reserved placeholder was 60 px in fake mode.

## 3. Root cause

1. `google_ad_sdk.dart:37` requests the **Large Anchored Adaptive** size, which is taller than a standard 50 dp banner. Measured real creative+container ≈ **85 dp**.
2. The slot is a fixed height in the persistent `Column`; changing it from fallback 60 to ~85 dp after startup jumps the layout and shortens every route.
3. `BannerHost` wraps the fixed `SizedBox(height: height)` in `SafeArea(top:false)` (`banner_host.dart:53-56`), so the bottom gesture inset is added on top of the banner height; the route loses height + inset while the ad itself uses only part of the white box.
4. The `ColoredBox` is white (`banner_host.dart:59`), and `AdaptiveBannerView` leaves white filler below the creative when the container is taller than the loaded ad, making the box look larger than the ad. On failure/loading the 60–85 dp white box stays by design (`ads_plan.md`).

## 4. Evidence

- Level: **MEASURED** from existing emulator reference screenshots `docs/reference/ads_home.png` (= `screens/banner_home_emulator_1440x3120.png`) and `docs/reference/ads_game.png` (= `screens/banner_game_emulator_1440x3120.png`); pixel probe log `screens/audit_images.log`.
- Pixel measurements (physical px, DPR 3.5):
  - White banner region begins ≈ y=2738 (row 2736 mixed avg 190, row 2740 white 253) and ends at y=3036 where the black nav bar starts (3036–3120 = 84 px = 24 dp).
  - Banner height ≈ 298 px / 3.5 = **85.1 dp**.
  - Blue ad creative occupies y≈2752–2868; white filler 2956–3036 (≈80 px = 23 dp of white below/around creative).
  - Logical screen height 891.4 dp. Banner ≈ **9.6%** of screen height. The 60 dp fallback slot is 6.7%; real slot is ≈25 dp (+42%) taller.
  - Comparison: standard 50 dp fixed banner = 50 dp (5.6% of screen); standard anchored steps are 32/50/90 dp by device height; no standard 50 dp option is used here.
  - Same box appears on Home and Game (one persistent banner view); Level Complete was not separately measured in the current run, but uses the same persistent host/route builder.
- Real-SDK integration re-run: **not possible**. `integration_test/audit_banner_probe_test.dart` (temporary) compiled, then Gradle failed with `Could not close incremental caches` for `audioplayers_android`, `in_app_purchase_android`, `webview_flutter_android`; `adb uninstall` also failed. Log `screens/audit_banner_it.log`. The SDK's returned number in this run is therefore **UNKNOWN**; the rendered 85 dp is MEASURED from the existing screenshot.
- Existing device history (`docs/ads_device_check.md`): real-SDK smoke passed earlier with `bannerSize` non-null, SDK init timed out at 2 s and retried on resume.

## 5. What the fix would need

- Decide desired banner type: a standard 50 dp banner (`AdSize.banner` / anchored adaptive small) or keep adaptive but accept ~85 dp. Recommendation: use standard anchored adaptive banner (smaller than large anchored) or a fixed 50 dp banner; reserve the exact returned height.
- Include the bottom inset **inside** the slot height (or use `SafeArea` inside the fixed box and measure the total), so the route does not lose `height + inset`.
- Match container to creative height; remove extra white area (use a transparent/neutral container, or size the slot to the actual ad view). If ads are unfilled/failed, decide whether to collapse the slot or keep a reserved box (current docs say reserve; collapsing avoids empty white space but causes layout shift).
- Avoid post-startup height jump: either pre-compute before first frame where possible, use a fixed 50 dp slot, or animate/accept one shift; update `bannerSlotHeightProvider` fallback consistently (60 px vs 60 dp comment).
- Keep the one persistent banner below the navigator (or move to an overlay if it must not shrink routes), and re-check tutorial/dialog overlay coordinates (issue 7) now that route height changes.
- Log one startup line with `widthDp`, returned `AdSizeInfo`, slot height, inset and rendered box height for the owner's device test.

## 6. Rules and validations

- On the emulator, rendered banner + nav inset occupies the exact chosen height; % of screen stays at or below the documented limit (50 dp = 5.6%, ≈85 dp = 9.6% only if chosen).
- No route loses height twice for the system inset; bottom content/buttons are not clipped on 360×640, 390×844, 430×932.
- Banner remains below dialogs/sheets, one instance across Home/Game/Level Complete, hidden on splash, hidden/0 when ads removed or consent denied.
- Unfilled/error state has no large white box (or has the explicitly approved reservation policy).
- No regression in ad retry/backoff or startup timeout.

## 7. Tests to add

- Widget test with fake `adsRuntime.bannerSize` (e.g. 50, 60, 85): `BannerHost` height, inset inclusion, route height = screen − banner − inset, no overflow on 360×640.
- Widget test: unfilled/error/loading state renders expected container (transparent or reserved).
- Pixel/golden test at one size for Home/Game/Level Complete with banner.
- Real-device check: log widthDp, SDK size, slot height, rendered box height; screenshot on emulator with test ads.

## 8. Risks and side effects

- Changing AdSize type may reduce fill/revenue (standard 50 dp is less tall than large anchored; large anchored was chosen for a reason; check account performance before switching).
- Collapsing the banner on failure changes layout while playing; keeping 60/85 dp white box is ugly but stable.
- Moving the banner into an overlay would let dialogs cover it (current design intentionally keeps it below), and would require tutorial geometry changes.
- `SafeArea` fix changes all screen bottom paddings; golden tests and layout matrix (7 routes × 3 sizes × 2 text scales) must be rechecked.

## 9. Open questions

- Which height do you want: fixed 50 dp, standard anchored adaptive (32/50/90 dp by device), or keep large anchored (~85 dp)? Recommendation: standard anchored adaptive with exact height reservation.
- When the banner is not loaded (no fill/offline), should the area collapse to 0 or stay reserved? Recommendation: collapse after timeout only if it does not cause mid-level jump; otherwise keep reserved but transparent.
