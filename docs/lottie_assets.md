# DiceDoku — Lottie assets

Checked `row_assets/` (including any folder suggesting Lottie JSON): there is
no `row_assets/lottie/` folder and no `.json` file anywhere under `row_assets/`.
No candidate animation exists, so no file was copied, invented or hand-written.
`assets/lottie/` holds only `.gitkeep` and is registered in `pubspec.yaml`.

Result: all seven roles use their existing code-drawn fallback. A valid file
dropped at `assets/lottie/<name>.json` (passing `tool/check_lottie.dart` and
with a credit entry) is picked up with no code change.

## confetti_burst

| Field | Value |
|---|---|
| File name | `assets/lottie/confetti_burst.json` (not shipped) |
| Source URL | — no candidate in `row_assets/` |
| Author | — |
| License | — |
| Size | — |
| Duration | — (cap 3000 ms) |
| Frame rate | — |
| Status | Fallback in use: `ConfettiLayer` |

## sparkles

| Field | Value |
|---|---|
| File name | `assets/lottie/sparkles.json` (not shipped) |
| Source URL | — no candidate in `row_assets/` |
| Author | — |
| License | — |
| Size | — |
| Duration | — (loop, only while the screen is visible) |
| Frame rate | — |
| Status | Fallback in use: `_SparklesPainter` in `level_complete_page.dart` |

## chest_open

| Field | Value |
|---|---|
| File name | `assets/lottie/chest_open.json` (not shipped) |
| Source URL | — no candidate in `row_assets/` |
| Author | — |
| License | — |
| Size | — |
| Duration | — (cap 2500 ms) |
| Frame rate | — |
| Status | Fallback in use: `ChestArt` + 420 ms scale `_open` controller |

## coins_burst

| Field | Value |
|---|---|
| File name | `assets/lottie/coins_burst.json` (not shipped) |
| Source URL | — no candidate in `row_assets/` |
| Author | — |
| License | — |
| Size | — |
| Duration | — (cap 2200 ms) |
| Frame rate | — |
| Status | Fallback in use: reserved `RewardDialog` slot (empty) |

## heart_break

| Field | Value |
|---|---|
| File name | `assets/lottie/heart_break.json` (not shipped) |
| Source URL | — no candidate in `row_assets/` |
| Author | — |
| License | — |
| Size | — |
| Duration | — (cap 1500 ms) |
| Frame rate | — |
| Status | Fallback in use: `HeartIndicator` break trigger |

## heart_refill

| Field | Value |
|---|---|
| File name | `assets/lottie/heart_refill.json` (not shipped) |
| Source URL | — no candidate in `row_assets/` |
| Author | — |
| License | — |
| Size | — |
| Duration | — (cap 1200 ms) |
| Frame rate | — |
| Status | Fallback in use: `_HeartsRow` static hearts |

## tutorial_hand

| Field | Value |
|---|---|
| File name | `assets/lottie/tutorial_hand.json` (not shipped) |
| Source URL | — no candidate in `row_assets/` |
| Author | — |
| License | — |
| Size | — |
| Duration | — (loop) |
| Frame rate | — |
| Status | Fallback in use: `_BobbingHand` (tutorial) and code-drawn pointer (Clear Decoys) |

## Credit rule

Every shipped file must have a credit entry (author, license, source URL) in
`assets/credits/CREDITS.md`; `test/lottie/credits_lottie_test.dart` fails if a
shipped file has no entry.
