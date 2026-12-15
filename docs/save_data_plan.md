# Save data plan — persistent profile, economy, hearts, daily reward

Replaces the in-memory mock providers (`playerMockProvider`, `settingsMockProvider`,
`dailyRewardMockProvider`) with a real, tested, persistent data layer.

## Packages

- `path_provider` — app documents directory for the save folder.
- `clock` — injectable time source. Every time-dependent class reads a `Clock`
  from `clockProvider`, so tests use `FakeClock`.

No Hive, no code generation, no singletons or static mutable state.

## Layers

```
UI pages / dialogs
      |  watch / call
Riverpod controllers (profileProvider, heartsProvider, dailyRewardProvider,
                      settingsProvider, localeOverrideProvider, gameControllerProvider)
      |  pure rules + transactions
Domain (PlayerProfile, HeartRules, DailyRewardRules, LevelStarsCodec,
        ProfileMigrations, EconomyService)
      |  load / save
Repositories (ProfileRepository, PersistentSettingsRepository,
              PersistentLocaleRepository, InProgressStore)
      |  serialized, debounced, atomic writes
WriteQueue -> JsonStore (FileJsonStore on device, MemoryJsonStore in tests)
```

## Files

```
lib/core/storage/
  json_store.dart            abstract JsonStore
  file_json_store.dart       atomic write, .bak fallback, corrupt quarantine
  memory_json_store.dart     tests and fakes, write failure switch
  write_queue.dart           single writer, 400 ms debounce, flushNow()
lib/core/time/clock_provider.dart
lib/core/config/game_economy_config.dart
lib/app/bootstrap.dart       loads store, profile, settings, locale before runApp
lib/features/profile/
  domain/player_profile.dart
  domain/profile_migrations.dart
  domain/level_stars_codec.dart
  data/profile_repository.dart
  application/profile_controller.dart
  application/economy_service.dart
lib/features/hearts/
  domain/heart_state.dart
  domain/heart_rules.dart
  application/hearts_controller.dart
lib/features/rewards/
  domain/daily_reward_table.dart
  domain/daily_reward_rules.dart
  application/daily_reward_controller.dart
lib/features/game/data/in_progress_store.dart
lib/features/settings/
  domain/settings_state.dart
  data/settings_repository.dart
  data/persistent_settings_repository.dart
  data/locale_repository.dart
  data/persistent_locale_repository.dart
lib/core/ads/rewarded_ad_seam.dart
lib/features/dev_gallery/save_lab_page.dart
```

Deleted: `lib/features/home/data/mock/player_mock.dart`,
`lib/features/settings/data/mock/settings_mock.dart`,
`lib/features/rewards/data/mock/daily_reward_mock.dart`.

Kept mocks (with their "MOCK" marker): shop catalog, banner ads, purchases,
audio, rewarded ad seam.

## Data flow

```
 app start
    |
    v
 bootstrap()
    |-- FileJsonStore(getApplicationDocumentsDirectory()/dicedoku)
    |-- WriteQueue(store, 400 ms)
    |-- ProfileRepository.load() --> ProfileMigrations.migrate -> PlayerProfile
    |-- SettingsDocument.load()   --> SettingsState + localeTag
    v
 ProviderScope(overrides) -> runApp            (no screen flashes defaults)

 user action (tap booster, win, lose, claim, toggle)
    |
    v
 controller / EconomyService -> validate -> one new PlayerProfile
    |                                   |
    | commit state (profileProvider)    +--> WriteQueue.scheduleWrite('profile')
    v
 UI rebuilds from the new profile
    |
    v
 WriteQueue flushes after 400 ms (or flushNow on background / win / buy / spend)
    |
    v
 FileJsonStore: tmp -> flush -> main.json (old good file kept as .bak)
```

Three separate files:

- `dicedoku/profile.json` — player profile, economy, hearts, daily reward, progress.
- `dicedoku/settings.json` — toggles and `localeTag`.
- `dicedoku/game_in_progress.json` — the board of the level in progress.

A corrupt game save never touches the profile.

## Decisions

- Save names are base names (`profile`, `settings`, `game_in_progress`);
  `FileJsonStore` adds `.json`, `.tmp`, `.bak` and `.corrupt.<ms>`.
- Undo history is not saved. After a resume, Undo starts empty.
- The hint inventory is retired: the profile keeps only undo, clearDecoys and
  reveal boosters.
- Unknown top-level keys of a newer schema version are kept in `extras` and
  written back untouched. Known fields are read tolerantly; bad values fall back
  to defaults, never a crash.
- Recent grant ids (last 20) are stored in the profile so a repeated win,
  chest or daily claim cannot pay twice.
- Rewarded ads go through `rewardedAdProvider` (`RewardedAdSeam`). Debug builds
  return true; release builds return false until the ad layer exists.
- Clearing `nextRefillAtUtc` when hearts are full is the only timer state;
  `lastSeenUtc` is the rollback guard.
- Bootstrap builds the ProviderScope overrides; the in-memory defaults stay for
  tests, where `initialProfileProvider` / `initialSettingsProvider` can be
  overridden directly.

## Test list (new)

Unit (pure Dart, FakeClock):

- Storage: atomic write keeps old file on failure (Memory store switch and a
  real temp dir), `.bak` recovery, corrupt quarantine (max 3), write queue
  ordering, debounce, `flushNow`.
- Profile: JSON round trip, migration chain with a v0 fixture, newer version
  keeps unknown keys, stars codec round trip over 10000 levels and size.
- Economy: atomic transactions, no negative values, buy / insufficient funds,
  idempotent grants, win reward once, replay pays nothing, first Clear Decoys
  free, chest pending and open, reset keeps settings.
- Hearts: lose starts timer, 30:00 grants and 29:59 does not, several intervals
  carry the remainder, cap at 5 clears timer, losing at 0 does nothing,
  rollback guard, resume after rollback, JSON round trip, unlimited hearts,
  level start rules, coin refill and ad refill paths.
- Daily reward: first claim, next day, missed day resets, same day twice
  rejected, day 7 then day 1, clock moved back, time zone change, idempotent.
- In progress: JSON round trip for GameState, stale save ignored, corrupt save
  deleted.

Widget (existing sizes only):

- Home hearts timer only below 5 hearts, PLAY at 0 hearts level 11 opens
  NoHeartsDialog and level 10 starts, dialog refill by fake ad and by coins,
  insufficient coins toast, BoosterEmptyDialog buy flow, lose deducts one heart
  once, daily dot and splash auto-open only when claimable, completed screen
  chest bar from the profile, settings toggles and language persist, Reset
  progress, save lab buttons.

Integration (emulator, file store in a temp dir):

- (a) win level 1, restart, level 2 and earned coins stay; (b) start level 12,
  place a die, restart, PLAY resumes the board; (c) lose a limited level with
  a fake clock, restart, heart stays lost; (d) change language and a setting,
  restart, both stay.
