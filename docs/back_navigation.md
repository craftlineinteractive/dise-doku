# Back navigation rules

Installed versions checked: Flutter 3.44.9 (Dart 3.12.2), `go_router` 18.1.4.

## Installed API facts (not assumed)

- `PopScope<T>` has `canPop` and `onPopInvokedWithResult(bool didPop, T? result)`
  (`packages/flutter/lib/src/widgets/pop_scope.dart`). The callback runs after
  the pop was handled. `canPop: false` blocks the pop of the route that has the
  `PopScope`; every `PopScope` in the subtree must allow the pop for it to
  happen. Android predictive back does not animate when `canPop` is false.
- `go_router` 18.1.4 uses GoRouter's own delegate; `handlePopRoute` on the
  root navigator asks the current route (`ModalRoute.popDisposition`) and
  therefore reaches page `PopScope`s. Router branch pages from `go_router` get
  their own `PopScope` (`builder.dart`), so page-level `PopScope` is the
  supported place to take over system back.
- Android 13+ predictive back: the Flutter Android embedding reads
  `android:enableOnBackInvokedCallback` from the manifest
  (`FlutterActivityAndFragmentDelegate.ON_BACK_CALLBACK_ENABLED_KEY =
  "enableOnBackInvokedCallbackState"`, `FlutterFragmentActivity` comment
  aligns its `onBackPressed` with `FlutterActivity` for that manifest flag).
  The manifest had no such attribute, so the app did not opt in. We added
  `android:enableOnBackInvokedCallback="true"` to `<application>` so Android 13+
  sends back events through the same Flutter/PopScope path on every page.
  Every page that takes over back now installs a `PopScope` through
  `BackScope`.

## Policy table (implemented in `BackScope` + `BackPolicy`)

| Route / overlay | Back action | Implementation |
|---|---|---|
| `/splash` | Ignored | `BackScope(action: ignore)` -> `PopScope(canPop: false)` with no action |
| `/home` | First back: "Press back again to exit" toast; second back within 2 s calls `SystemNavigator.pop()`; otherwise the window resets | `BackScope(action: exitOnSecondPress)` keeps existing `HomePage._handleBack` |
| `/settings`, `/shop`, `/levels`, `/credits` | Pop to the previous screen; if nothing to pop, go to Home. Never exits the app | `BackScope(action: popOrHome)`: `canPop` is `router.canPop()`; when false, `go('/home')` |
| `/game/:level` | Leave flow (Step 3): no dialog if the attempt is not started; confirm dialog otherwise. Back during the finish hop animation, a tutorial, or an ad does nothing | `BackScope(action: leaveGame)` calls `GamePage._requestLeave()` (single flight) |
| `/level-complete/:level` | Same as its Home button (go Home, with the usual interstitial). Ignored during the finish hop animation | `BackScope(action: completeToHome)` calls `_home()`; blocked while `_leaving`/finishing |
| Dialog / sheet (dismissible) | Closes the top dialog or sheet first | `showGameDialog` -> `PopScope(canPop: dismissible)`; `showGameBottomSheet` route pops by default |
| Non-dismissible dialog / sheet | Ignored | `showGameDialog(dismissible: false)` -> `PopScope(canPop: false)` |
| Forced tutorial (`TutorialOverlay`, `ClearDecoysTutorial`) | Ignored | `GamePage` ignores back while `_tutorialActive` or `_clearTutorialActive` |
| Rewarded ad loading overlay | Ignored | `BackScope` ignores back while `adLoadingProvider.visible` |
| Purchase in progress | Ignored | `BackScope` ignores back while `PurchaseService.buying` or restoring |
| Dev routes `/dev/*` | Normal pop | No page `PopScope`; system pop works |
| Direct cold start / deep link on non-Home route | Empty stack: back goes Home (or the table's action for that route), never exits the app | `BackScope` fallback `go('/home')` when `!router.canPop()` |

## Navigation stack changes

- `AppNavigation` now pushes Settings, Shop, Map and Credits from Home:
  `pushSettings`, `pushShop`, `pushLevels`, `pushCredits` use `push()`. Old
  `goSettings`/`goShop` etc. names now push so the stack is Home + page.
- Flows that replace a page use `go()`:
  - Game win -> `/level-complete/:level` uses `go`.
  - Level Completed Continue -> `/game/:next` uses `go`.
  - Game leave confirmed / Level Completed Home -> `/home` uses `go`.
- Home stays the root for the normal flow. A direct route starts with an empty
  stack; its `BackScope` goes Home instead of calling `SystemNavigator.pop`.
- AndroidManifest: `android:enableOnBackInvokedCallback="true"` added on
  `<application>` (reason above).

## Verification

- Widget matrix: `test/navigation/back_matrix_test.dart` pumps every route and
  dialog/sheet, calls `tester.binding.handlePopRoute()` (the same path the
  Android back key takes into Flutter), asserts the screen after back and that
  `SystemNavigator.pop` is requested only on the Home double back (mocked
  platform channel).
- Device: integration test on `emulator-5554` drives the same pop handler and
  tries real `adb shell input keyevent 4` for Home -> Settings/Shop/Map ->
  back, game (not started) -> back, Home -> back -> toast -> back -> app leaves
  foreground. Results in `docs/fix1_verification.md`.
