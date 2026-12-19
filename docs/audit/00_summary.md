# DiceDoku pre-launch audit — summary

Audit date: 2026-12-19. Scope: 20 pre-launch issues, audit only, no production changes.
Baseline commit: `df852de docs(map): performance and device check`.

## Baseline checks

| Check | Command | Result | Evidence |
|---|---|---|---|
| Static analysis | `flutter analyze` | EXIT 0 — "No issues found! (ran in 120.7s)" | `/tmp/audit_analyze.txt` |
| Full tests | `flutter test --reporter compact` | EXIT 0 — **+1297: All tests passed!** | `screens/baseline_test.log` |

These are the reference counts for the fix prompts.

## Evidence limits

- I cannot hear audio or see motion. Audio findings are from source and logs, not listening. Animation findings are from code and geometry, not watching the screen.
- `adb` taps do not work on the emulator. Back navigation, tutorials, hearts and chest UI were reproduced with temporary widget tests (all deleted before commit).
- A new real-SDK emulator integration probe did **not** build: Gradle failed with `Could not close incremental caches` for `audioplayers_android`, `in_app_purchase_android`, `webview_flutter_android` (`screens/audit_banner_it.log`). Banner numbers come from existing emulator reference screenshots plus code. Audio latency on device is **UNKNOWN**.
- Image reading is not available to me directly (it returns `[image omitted]`). App icon and banner measurements were made by pixel analysis scripts. Screenshots are included for the owner to view.
- Widget tests used existing sizes (360x640, 390x844, 430x932, goldens 420x900). No emulator display setting was changed.

## Issue table

| # | Title | Evidence | Root cause (one line) | Severity | Fix size | Touches data/levels | Depends on decision |
|---|---|---|---|---|---|---|---|
| 1 | One forest map theme | CODE-ONLY (MEASURED theme list) | `themeFor()` rotates 10 base themes and applies hue/decor variants per section (`section_theme.dart:447-515`); MapLab exposes all of them | major | L | no | yes |
| 2 | Back closes the app | REPRODUCED | Home/Settings/Shop/Map use `go()` (stack replace) and only Home has a PopScope; other pages have no PopScope (`app_navigation.dart:8-28`) | blocker | M | no | no |
| 3 | Home title and moving dice | CODE-ONLY + MEASURED icon pixels | Home draws one-line navy "DiceDoku" (`game_logo.dart:94-105`) with three small dice; icon has two-line yellow "Dice"/"Doku" over three dice | major | M | no | yes |
| 4 | PLAY button animation | CODE-ONLY | `_PlayBlock` has no idle animation on purpose (`home_page.dart:224`); only shared press scale 0.95 + release bounce exists | minor | S | no | yes |
| 5 | Remove coins | CODE-ONLY | Coins are a profile field, currency for boosters/heart refill, every reward track and three store products | major | L | no (product IDs obsolete) | yes |
| 6 | Banner too big | MEASURED | Large anchored adaptive size ≈85 dp is reserved in a Column below the Navigator with a white `ColoredBox` and SafeArea outside the fixed height; fallback stays 60 dp | major | M | no | yes |
| 7 | Tutorials and explanations | REPRODUCED | Level 1 overlay is two text bubbles using full `MediaQuery.sizeOf` height while the route is ~60 px shorter (banner); Clear Decoys hand is 28 px below the overlay bottom; no Reveal tutorial | major | L | no | yes |
| 8 | SFX delay | CODE-ONLY (device latency UNKNOWN) | Each fire-and-forget SFX awaits `setVolume` then `resume` (two platform round trips); lowLatency SoundPool reuse has no completion reset in the plugin | major | M | no | yes |
| 9 | Sound rules | CODE-ONLY | Seven UI feedback hooks map to five distinct UI SFX incl. toggle/dialog; three music tracks `menu/gameA/gameB`, game alternates by parity | minor | M | no | yes |
| 10 | Hearts rules | REPRODUCED (scenarios) | Heart is lost only on `GameStatus.lost`; there is no started-level/leave charge; heart chip is not tappable; direct `/game/:level` bypasses the gate | major | M | no | yes |
| 11 | Daily multi-reward days | CODE-ONLY | `DailyRewardEntry` holds one kind plus optional `bonusCoins`; day 6 has one item and day 7 one item + 300 coins | major | M | no | yes |
| 12 | Chest ranges and animation | REPRODUCED (screens/text) | `_ChestCard` is always built; levels 1–10 show a dimmed locked card; bar fill is a static fraction with no tween; only ready-chest bobs | major | M | no | yes |
| 13 | Well shadow and die gap | MEASURED (code ratios) + reference images | Top/left shadow 7% cell vs bottom/right highlight 2.5%; die rim 3.5% per side but resting beige lip fills the bottom gap | major | M | no | yes |
| 14 | Boosters and level data | MEASURED (JSON probe) + CODE-ONLY | Starter stock lacks 3 hints; unlocks are 1/1/12/16; decoys appear from level 11 and hidden clues from level 16 max 1; 10000 sections are 45/40/15 | blocker | L | yes | yes |
| 15 | Boosters at zero | CODE-ONLY | `allowEmptyTaps: true` opens `BoosterEmptyDialog` instead of disabling; no green ad chip; ad races are not guarded against level change | major | M | no | no |
| 16 | HARD level banner | MEASURED (JSON) + CODE-ONLY | No HARD banner exists; tier is in `LevelDefinition.tierName`; JSON has exactly 15 hard levels per section | minor | M | no | yes |
| 17 | Validation matrix | CODE-ONLY | Several missing guards: direct game route, third booster arg, life-cycle races; full table in `validation_matrix.md` | major | L | no | partial |
| 18 | Interstitial frequency | CODE-ONLY | Policy requires level ≥5, 3 completions, 180 s gap, 5 min grace, cap 8/day (`interstitial_policy.dart:21-48`) | major | S–M | no | yes |
| 19 | Rate prompt | CODE-ONLY + docs lookup | No `in_app_review`/Play Core; Settings Rate is a "not connected" toast; no popup, no profile fields | major | M | no (schema bump) | yes |
| 20 | Settings cleanup | CODE-ONLY | Two GamePanels; Privacy/Terms are rows with placeholder InfoDialog text; Reduce motion is stored and read by ~14 files; no MediaQuery.disableAnimations use | minor | M | no (saved field) | yes |

Severity scale: blocker = breaks a core flow or blocks the launch list; major = visible wrong behavior or a required feature is missing; minor = polish or consistency.

## Top findings by severity (details in the issue files)

1. **#14 Boosters/levels** — inventory, unlock levels and hidden/decoy rules do not match the request; regenerating all 10,000 levels changes every level and invalidates saved games.
2. **#2 Back navigation** — back exits the app from Home, Settings, Shop, Map and direct routes (`REPRODUCED`, `screens/audit_back.log`).
3. **#10 Hearts** — no charge for leaving a started level; no heart-chip sheet; direct `/game/:level` skips the heart gate (`REPRODUCED`, `screens/audit_hearts.log`).
4. **#7 Tutorials** — level 1 bubble overflows the route by 26 px; Clear Decoys hand sits 28 px under the banner area; no Reveal tutorial (`REPRODUCED`, screenshots).
5. **#6 Banner** — real banner ≈85 dp (9.6% of screen height) vs 60 dp slot; white filler below the creative; persistent layout shift.
6. **#5 Coins** — removal reaches profile, economy, shop, rewards, lucky spots, l10n, tests and goldens.
7. **#15 Zero-stock boosters** — count 0 is tappable and opens a dialog; requested green ad chip and direct rewarded flow do not exist.
8. **#1 Map themes** — 10 base themes, 10 variants each, 31 decor kinds and MapLab remain, against one forest theme.
9. **#12 Chest** — locked chest card shown on levels 1–10; no progress animation; bar jumps.
10. **#8 SFX path** — two awaited platform channel calls per SFX after a 40 ms drop window; lowLatency reuse risk in the plugin (device latency not measured).

## How to read the files

- `01_level_map.md` … `20_settings.md`: each uses the same 9-section template.
- `validation_matrix.md`: issue 17 action × precondition table.
- `conflicts_and_decisions.md`: every conflict with options and recommendation; numbered decisions are repeated in the final report.
- `coin_usage_map.md`: issue 5 complete coin inventory.
- `extra_findings.md`: bugs not on the list.
- `fix_plan_proposal.md`: safe prompt order and one-time schema bump list.
- `screens/`: screenshots and raw probe logs (names match the issue files).
