# 02 — Back navigation closes the app

## 1. What I reported (shortened)

Pressing back closes the whole app. Trace the router: where `go()` is used instead of `push()`, whether `/home` is the only route in the stack, PopScope/WillPopScope usage, double-back logic, Android predictive back (`enableOnBackInvokedCallback`), dialogs/sheets consuming back, Level Complete, game leave dialog, settings, shop, map. Build a table: screen → expected → current, reproduced with a test.

## 2. Current behavior

- Routes (`lib/core/routing/app_router.dart`): `/home`, `/levels`, `/settings`, `/shop`, `/credits`, `/game/:level`, `/level-complete/:level`, dev routes.
- Navigation helper (`lib/core/routing/app_navigation.dart`):
  - `goHome/goLevels/goShop/goSettings/goCredits` call `go(...)` (lines 8–17), which replaces the route stack in GoRouter.
  - `openLevel` uses `push(AppRoutes.gameFor(level))` (line 20).
  - `backOrHome` (lines 23–29) calls `router.canPop()` then `pop` else `goHome`.
- Home (`lib/features/home/presentation/pages/home_page.dart:109-121`): `PopScope(canPop: false, onPopInvokedWithResult: _handleBack)`. `_handleBack` (lines 66–75): first back shows toast `homeExitHint` ("Press back again to exit"); second within 2 s calls `SystemNavigator.pop()`.
- Game (`lib/features/game/presentation/pages/game_page.dart:590-...`): `PopScope(canPop: false, ...)`, opens leave `ConfirmDialog`; back does not exit while playing.
- Level Complete (`lib/features/game/presentation/pages/level_complete_page.dart:249-254`): `PopScope(canPop: false)`, calls `_home()` → `_leave(toHome: true)`.
- Settings (`settings_page.dart:70`), Shop (`shop_page.dart:214`), Map (`level_map_page.dart:452`), Credits (`credits_page.dart:53`): **no PopScope**; top-bar back arrow calls `context.backOrHome()`, but system back goes straight to Android.
- Android manifest (`android/app/src/main/AndroidManifest.xml`): no `android:enableOnBackInvokedCallback` on `<application>` or `<activity>`. Target SDK decides the default; predictive back animations are not opted in.
- Dialogs/sheets use `showGameDialog`/`showModalBottomSheet`/`ConfirmDialog`/`InfoDialog`; back dismisses the top dialog/sheet first (verified for Settings Privacy InfoDialog).
- Settings/Shop/Map/Credits are reached with `go()` from Home, so `canPop()` is false and `SystemNavigator.pop()` runs on system back.

## 3. Root cause

`app_navigation.dart:8-17` uses `go()` for tab-like pages instead of `push()`, and only Home and Game/LevelComplete install a `PopScope`. On Settings, Shop, Map and Credits, system back is not intercepted, so Android finishes the activity (`SystemNavigator.pop`) instead of returning to Home. The manifest has no predictive-back opt-in.

## 4. Evidence

- Level: **REPRODUCED** with temporary `test/audit_back_nav_probe_test.dart` (deleted). Log: `screens/audit_back.log`.

| Screen / route | Expected back | Current back (test) | Result |
|---|---|---|---|
| Home | First back toast, second exits app | `canPop=false`, back stays on `/home`, `systemPopCalls=1` on second | OK |
| Settings from Home | Back to Home | stays `/settings`, `systemPopCalls=1` (app exits) | **WRONG** |
| Shop from Home | Back to Home | stays `/shop`, `systemPopCalls=1` (app exits) | **WRONG** |
| Map from Home | Back to Home | stays `/levels`, `systemPopCalls=1` (app exits) | **WRONG** |
| Settings → Privacy InfoDialog | Close dialog, stay Settings | dialog closes, route stays Settings | OK |
| Credits direct | Back to Home | `SystemNavigator.pop` (app exits); unreachable from UI (extra finding) | **WRONG** |
| Direct `/settings`, `/shop`, `/credits`, `/levels` (deep link) | Home (or safe fallback) | `SystemNavigator.pop` (app exits) | **WRONG** |
| Game level 5 | Leave dialog; second back? | first back opens leave dialog, route `/game/5`, dialog stays on second | OK (leave dialog) |
| Level Complete 5 | Back → Home | goes `/home` via PopScope | OK |
| Home → Game via `openLevel` (push) | Back opens leave dialog; Leave returns to previous page | push/pop used | OK |

- Raw lines: `AUDIT_BACK ...` in `screens/audit_back.log`. Also `creditsPath` and `goCredits()` exist but there is no Settings entry point.
- Predictive back: manifest grep shows no `enableOnBackInvokedCallback`; code analysis only.

## 5. What the fix would need

- Decide desired back stack: keep `go()` for tab pages and add `PopScope` on Settings/Shop/Map/Credits that routes to Home (`context.goHome()`) when `!didPop`; or make those routes `push()` from Home and let default pop work.
- Add a shared back behavior widget/helper for secondary pages so every page handles system back the same way, including direct deep links with an empty stack.
- Make `backOrHome()` consistent with system back (same destination).
- Level Complete: confirm `_leave(toHome:true)` runs interstitial exactly once; guard if leaving during finish animation.
- Android predictive back: add `android:enableOnBackInvokedCallback="true"` only after verifying all PopScopes/animations on Android 13+ (or leave off deliberately).
- Keep dialog/sheet routes consuming back before the page.
- Decide Credits entry point or delete dead route/navigation (extra finding).

## 6. Rules and validations

- System back on Home: first shows exit toast, second within 2 s exits; no immediate exit.
- Back on Settings/Shop/Map/Credits: returns to Home (or previous page) and never exits the app.
- Back on Game: opens leave dialog; never exits the app while in a level.
- Back on Level Complete: runs the same leave logic as Continue/Home (no double navigation, no double interstitial).
- Dialog/sheet open: back closes only the top dialog/sheet.
- Direct routes: never exit to launcher because the stack is empty.
- If predictive back is enabled, every PopScope route handles both gestures and buttons.

## 7. Tests to add

- Widget test simulating system back on every route from Home and direct entry; assert route after back and zero `SystemNavigator.pop` calls except Home double-back.
- Back on Level Complete triggers leave flow once; back on Game opens leave dialog; back closes InfoDialog/language sheet.
- Test that Home `goSettings`/`goShop`/`goLevels` route back target is Home.
- If manifest opt-in added: test/instrumented check for predictive back callback (or documented manual device check).

## 8. Risks and side effects

- Changing `go()` to `push()` can grow the stack (Home → Shop → Home …) and change music observer behavior (`MusicNavigatorObserver`) and map walk triggers.
- Adding PopScope to pages can interfere with dialogs/bottom sheets if the page receives pop before the overlay.
- Level Complete back currently triggers interstitial via `_home()`; changing routing must keep `_leaving` single-shot.
- Predictive back opt-in changes system animation behavior and may require Android 13+ testing.

## 9. Open questions

- Should back from Settings/Shop/Map always return to Home, or to the previous page if opened from elsewhere? Recommendation: return to previous if stack has one, else Home.
- Do you want Android predictive back enabled now? Recommendation: keep it off for this release unless tested on Android 13+.
- Should Credits be reachable (e.g. from Settings) or removed?
