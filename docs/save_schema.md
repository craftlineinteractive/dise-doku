# Save schema

Folder: `<app documents>/dicedoku/`. Schema version `4` for `profile.json` and
`1` for `game_in_progress.json`; `settings.json` is unversioned and tolerant.

## profile.json

Top-level key `schemaVersion` (int, default `4`).

| Key | Type | Default | Owner |
|-----|------|---------|-------|
| `schemaVersion` | int | `4` | profile |
| `currentLevel` | int 1..10001 (next level to play, 10001 = all done) | `1` | profile / progress |
| `highestCompleted` | int 0..10000 | `0` | profile / progress |
| `bestStars` | base64 string, one byte per level (0..3), 10000 bytes | `""` | profile / progress |
| `coins` | int >= 0 | `100` | economy |
| `boosters.undo` | int >= 0 | `3` | economy |
| `boosters.clearDecoys` | int >= 0 | `1` | economy |
| `boosters.reveal` | int >= 0 | `1` | economy |
| `hearts.count` | int 0..5 | `5` | hearts |
| `hearts.nextRefillAtUtc` | int millis or null | `null` | hearts |
| `hearts.lastSeenUtc` | int millis or null | `null` | hearts |
| `hearts.unlimitedUntilUtc` | int millis or null | `null` | hearts / purchases |
| `chest.pendingChests` | int >= 0 | `0` | rewards / chest |
| `chest.chestsOpened` | int >= 0 | `0` | rewards / chest |
| `flags.level1TutorialSeen` | bool | `false` | tutorials |
| `flags.clearDecoysTutorialSeen` | bool | `false` | tutorials |
| `flags.clearDecoysFreeUsed` | bool | `false` | economy |
| `dailyReward.lastClaimLocalDate` | string `yyyy-MM-dd` or null | `null` | daily reward |
| `dailyReward.lastClaimUtcMillis` | int millis or null | `null` | daily reward |
| `dailyReward.streakDay` | int 0..7 (0 = never claimed) | `0` | daily reward |
| `stats.levelsCompleted` | int >= 0 | `0` | stats |
| `stats.totalPlayedSeconds` | int >= 0 | `0` | stats |
| `stats.purchaseCount` | int >= 0 | `0` | purchases |
| `firstLaunchUtc` | int millis | now (UTC) on first install | profile |
| `lastInterstitialUtc` | int millis or null | `null` | ads / interstitial |
| `completedSinceInterstitial` | int >= 0 | `0` | ads / interstitial |
| `interstitialsToday` | int >= 0 | `0` | ads / interstitial |
| `interstitialsDate` | string `yyyy-MM-dd` or null | `null` | ads / interstitial |
| `adsRemoved` | bool | `false` | ads / purchases (single flag AdsGate reads) |
| `processedPurchaseIds` | list of up to 200 `{id, productId, utcMillis}` | `[]` | purchases |
| `entitlements.removeAds` | bool, mirrored from `adsRemoved` | `false` | purchases |
| `entitlements.owned` | list of owned non-consumable product ids | `[]` | purchases |
| `recentGrants` | list of up to 20 grant id strings | `[]` | economy |
| `luckySpots` | compact comma string of found ids `s<section>-<n>` (for example `s1-0,s2-1`) | `""` | map / lucky spots |
| `mapSeenLevel` | int 1..10000 (level the map avatar last stood on) | `1` | map |

Unknown top-level keys are kept in `extras` and written back unchanged.

## settings.json

| Key | Type | Default | Owner |
|-----|------|---------|-------|
| `musicOn` | bool | `true` | settings |
| `sfxOn` | bool | `true` | settings |
| `hapticsOn` | bool | `true` | settings |
| `reduceMotion` | bool | `false` | settings |
| `localeTag` | string or null (null = device language) | `null` | language |

## game_in_progress.json

| Key | Type | Default | Owner |
|-----|------|---------|-------|
| `schemaVersion` | int | `1` | game in progress |
| `level` | int | — | game in progress |
| `game` | GameState JSON (`GameState.toJson`, `schemaVersion 3`; includes `bonusMoves`, default `0`) | — | game in progress |
| `freeHintUsed` | bool | `false` | game in progress |
| `clearUsedFree` | bool | `false` | game in progress |
| `level1TutorialActive` | bool | `false` | game in progress |
| `clearDecoysTutorialActive` | bool | `false` | game in progress |
| `attemptId` | string | new id when missing | extra moves / ads |
| `extraMovesUsed` | bool | `false` | extra moves |

Undo history is stripped before saving: after a resume, Undo starts empty.

## Migration policy

- `ProfileMigrations.migrate(Map json)` runs a chain of step functions
  `v0 -> v1`, `v1 -> v2`, ... one version at a time until the current version.
- Version 1 was the first shipped version. v0 (legacy flat map with `coins`,
  `hearts` as an int, `level`, `boosters`) migrates to v1, then v1 to v2.
- v1 -> v2 adds `adsRemoved` (`false`), `lastInterstitialUtc` (`null`),
  `completedSinceInterstitial` (`0`), `interstitialsToday` (`0`) and
  `interstitialsDate` (`null`), keeping unknown keys. The v1 fixture lives at
  `test/fixtures/profile_v1.json`.
- v2 -> v3 adds `processedPurchaseIds` (`[]`), `entitlements`
  (`{removeAds, owned}`; `remove_ads` is added to `owned` when `adsRemoved`
  is true), and `stats.purchaseCount` (`0`), keeping unknown keys. The v2
  fixture lives at `test/fixtures/profile_v2.json`. `hearts.unlimitedUntilUtc`
  already existed and stays in the hearts object.
- v3 -> v4 adds `luckySpots` (`""`) and `mapSeenLevel`, set for existing profiles to `highestCompleted + 1` clamped to `currentLevel` (and to 1..10000) so migrated players do not see a long walk. The v3 fixture lives at `test/fixtures/profile_v3.json`.
- A file with a newer `schemaVersion` is loaded read-only-safe: known fields
  are read, unknown keys are kept, and the version number is written back
  unchanged.
- A missing or corrupt file loads defaults. A corrupt file is renamed
  `<name>.corrupt.<millis>` (at most 3 kept) and the previous good `.bak` is
  used when it exists. A corrupt `game_in_progress.json` is deleted with a log
  warning.

## Write policy

- All writes go through one `WriteQueue`: debounced 400 ms, one writer at a
  time, `flushNow()` on app pause, wins, losses, purchases and spends.
- `FileJsonStore.write`: write `<name>.tmp`, flush, copy the old good file to
  `<name>.bak`, rename `<name>.tmp` over `<name>.json`.
- `FileJsonStore.read`: read `<name>.json`; missing or corrupt falls back to
  `<name>.bak`; corrupt files are quarantined.
