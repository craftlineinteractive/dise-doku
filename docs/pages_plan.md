# DiceDoku pages — plan and result

All pages, navigation and mock state. No rules, no generator, no audio, ads,
IAP or persistence: every number below comes from a mock provider marked
`// MOCK - replace in logic phase`.

## Routes

| Path | Name | Page | Transition |
|---|---|---|---|
| `/splash` | splash | `SplashPage` | fade in (initial) |
| `/home` | home | `HomePage` | `gamePage` |
| `/levels` | levels | `LevelsPage` | `gamePage` |
| `/game/:level` | game | `GamePage(level)` | `gamePage` |
| `/settings` | settings | `SettingsPage` | `gamePage` |
| `/credits` | credits | `CreditsPage` | `gamePage` |
| `/shop` | shop | `ShopPage` | `gamePage` |
| `/dev/ui-gallery` | devGallery | `DevGalleryScreen` (debug only) | `gamePage` |
| `/dev/game-preview` | gamePreview | `GamePreviewScreen` (debug only) | `gamePage` |
| anything else | — | `NotFoundPage` | router `errorBuilder` |

Helpers: `AppRoutes` (paths + `gameFor(level)`), `AppNavigation` on
`BuildContext` (`goHome`, `goLevels`, `openLevel`, `goShop`, `goSettings`,
`goCredits`, `backOrHome`). Routes with parameters use `gameRoute(stateBuilder:)`
so the page is built inside the page builder and `GoRouterState` is valid.

Back behaviour: home asks twice ("Press back again to exit") before it closes
the app; `/game/:level` asks with `ConfirmDialog` before it leaves a level.

## Pages

### Splash
```
┌──────────────────────────┐
│      [dice] [dice] [dice] │  <- drop + bounce, then the wordmark
│        D i c e D o k u    │
│        ── light sweep ──  │
│         • • •            │  GameLoader
└──────────────────────────┘
```
Minimum 1.6 s, awaits `_preload()` (marked hook), then `go('/home')`.

### Home
```
coins   hearts 3/5              [settings]
        D i c e D o k u
        (3 floating dice)
        ┌──────────────┐
        │     PLAY     │  <- pulse every few seconds
        └──────────────┘
             Level 7
  (levels) (reward•) (shop) (no-ads)
              v1.0.0
```
No scroll at 360x640. PLAY → `/game/7` (or the NoHearts dialog at 0 hearts).

### Levels
```
 [<]   Levels            coins hearts
 ┌──────────────────────────────┐
 │  ◯ 8  (locked)               │  world banner at 31, 61, 91
 │      ◯ 7  (current, pulsing) │
 │  ◯ 6  ★★☆                   │
 │      ◯ 5  ★★★               │
 │  ...level 1 at the bottom... │
 └──────────────────────────────┘
```
`ListView.builder` over 10-level chunks; each chunk paints its own road piece
and its own world gradient; opens scrolled to the current level.

### Game shell
```
 [home] [restart]  Level 7  MOVES 24  ♥4/5
 ┌──────── board + clue gutters ────────┐
 │                                      │
 └──────────────────────────────────────┘
        tray of dice  +  selected lift
   Hint   Undo   Clear   Reveal
   (debug only: Force win / Force lose)
```

### Settings / Credits
```
 [<]  Settings
 ┌────────────────────────────────┐
 │ ♪  Music              [switch] │
 │ 🔊 Sound effects      [switch] │
 │ 📳 Haptics            [switch] │
 │ 👁  Reduce motion     [switch] │
 │ 🏆 Credits                     │
 │ ⟳  Restore purchases           │
 │ ⓘ  Privacy policy / Terms      │
 │ ★  Rate the game               │
 └────────────────────────────────┘
      [ Reset progress ]  (danger)
        version 1.0.0 (mock)
```

### Shop
```
 [<]  Shop                    coins
 [ Coins ][ Boosters ][ Special ]
 ┌────────────────────────────────┐
 │ BEST VALUE            artwork  │
 │ 500 coins                      │
 │ $1.99                 [ Buy ]  │
 └────────────────────────────────┘
      Restore purchases
```

### Daily reward
```
        DAILY REWARD
  ┌────┬────┬────┬────┐
  │ ✓  │ ✓  │ ●  │ 🔒 │   day 7 = chest
  ├────┼────┼────┼────┤
  │ 🔒 │ 🔒 │ 🔒 │ 🎁 │
  └────┴────┴────┴────┘
          [ Claim ]
```

## Providers (all mock, one file each)

| Provider | File | Replaces |
|---|---|---|
| `playerMockProvider` | `features/home/data/mock/player_mock.dart` | player profile, wallet, hearts, boosters, stars, tutorial flag |
| `settingsMockProvider` | `features/settings/data/mock/settings_mock.dart` | settings + reduce motion |
| `shopMockCatalogProvider` | `features/shop/data/mock/shop_catalog_mock.dart` | store catalog |
| `dailyRewardMockProvider` | `features/rewards/data/mock/daily_reward_mock.dart` | 7-day calendar + claim |
| `levelsMockProvider` | `features/levels/data/mock/levels_mock.dart` | level list + unlock state |
| `gameScreenMockProvider` | `features/game/data/mock/game_screen_mock.dart` | game phase (playing/won/lost) |
| `DemoBoardController` | `features/game/data/mock/demo_board_controller.dart` | tap-to-place demo (moved from the dev preview) |

## New shared widgets

| File | Why |
|---|---|
| `shared_widgets/layout/page_header.dart` | back + ribbon title + right slot (levels, shop, settings, credits) |
| `shared_widgets/controls/game_tab_bar.dart` | game segmented control (shop tabs) |
| `shared_widgets/motion/staggered_entrance.dart` | staggered slide/fade/pop, honours reduce motion |
| `shared_widgets/overlays/tutorial_overlay.dart` | spotlight + bubble + "Got it" |
| `shared_widgets/feedback/confetti_layer.dart` | code-drawn confetti fallback for the Lottie slot |

`GameLogo` lives in `features/splash/presentation/widgets/` and is imported by
home, so shared widgets never depend on a feature.

## Tests (`test/pages`)

| File | Covers |
|---|---|
| `pages_test_helpers.dart` | router pump helper, icon/home-action finders, toast flusher |
| `navigation_test.dart` | splash → home, PLAY → game, home actions, 404 page |
| `home_test.dart` | wallet/hearts, 0 hearts dialog, daily reward claim |
| `levels_test.dart` | node states, locked toast, unlocked node opens the game |
| `settings_credits_test.dart` | music toggle, reduce-motion row, credits + error state |
| `shop_test.dart` | coin tab, tab switching, purchase toast |
| `game_flow_test.dart` | force win/lose, leave confirm (button + system back), booster empty, tutorial |
| `goldens_test.dart` | Home, level map, Shop coins, Settings, Win, Lose, Daily reward |
| `layout_test.dart` | 8 routes at 360x640 (±1.3x), plus 390x844 and 430x932 |

## Deviations from the first plan

- The level map uses a `ListView.builder` of 10-level chunks instead of a
  `CustomScrollView`; each chunk is one `Stack` with a path painter and the
  nodes, which keeps the same lazy behaviour with less sliver plumbing.
- `BoosterButton`/`BoosterBar` gained `allowEmpty` / `allowEmptyTaps`, so a
  booster at 0 still opens the "no boosters left" dialog. Before this the
  control was disabled and the dialog unreachable.
- `PageHeader` uses a flexible ribbon in a row (no fixed 220 px ribbon), because
  coins + hearts + back do not fit at 360 px with 1.3x text.
- The tutorial uses one overlay for all steps (Next / Got it), not a per-step
  widget.
- No Lottie file ships yet: win/daily celebrations use `ConfettiLayer`, and the
  Lottie slot in `RewardDialog` stays reserved.
- `GameLogo` has a `showDice` flag so home can pair the wordmark with its own
  floating dice.
- Test names differ slightly from the plan (one file for settings + credits,
  one for navigation) to keep the file count low.
