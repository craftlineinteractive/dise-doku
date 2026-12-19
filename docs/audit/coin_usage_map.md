# Coin usage map (issue 5)

Evidence: **CODE-ONLY** from full grep/read of `lib/`, `test/`, `docs/` on baseline `df852de`. Every location below is a place coins are stored, earned, spent, shown, sold, tested or documented. Line numbers are from that baseline.

## 1. Stored data / schema

| Location | What | Notes for removal |
|---|---|---|
| `lib/core/config/game_economy_config.dart:6` | `starterCoins = 100` | Remove constant; new players no coins |
| `lib/core/config/game_economy_config.dart:14-22` | `priceUndo 50`, `priceClearDecoys 80`, `priceReveal 80`, `heartRefillPrice 90` | Remove all coin prices; replace heart refill with #10 decision |
| `lib/features/profile/domain/player_profile.dart` ~`coins` field, constructor, `copyWith` | `coins` int, default `starterCoins`, JSON key `'coins'` (serialize ~276, parse ~367-369) | Drop from schema or keep tolerant read; old saves with `coins` must load |
| `lib/features/profile/domain/player_profile.dart:236-240` | `boosters` JSON only undo/clear/reveal | Hint inventory separately re-enabled by #14 |
| `lib/features/profile/domain/profile_migrations.dart` | v3→v4 migration does not remove coins; schemaVersion 4 | Include coin removal in single schema v5 bump (with #14 hint inventory, #19 rate fields); tolerant old saves |
| `recentGrants` / `processedPurchaseIds` | Idempotent grant ledger (`economy_service.dart:166-195`) | Coin grant ids `win-*`, `chest-*`, `daily-*`, `lucky-*` remain as ids only if non-coin rewards remain; keep ledger for idempotency |
| `docs/save_schema.md` | documents `coins` / booster fields (lines ~17-30, 67-70) | Update docs |

## 2. Earned (sources)

| Source | Code | Amount today | Suggested replacement (decision) |
|---|---|---|---|
| First-time level win | `lib/features/game/domain/engine/level_score.dart` (`LevelScore.coins = 20 + 20*stars`); `EconomyService.completeLevel` (`economy_service.dart:197-243`) grants `win-<level>`, coins only on first completion | 20–80 coins once per level | Booster chance/booster items or hearts? Recommendation: 1 booster or 1 heart at milestones; see conflicts |
| Chest | `lib/features/rewards/data/chest_rewards.dart:39-45` (`100 + 20*number` coins + undo 1, clear from chest 2, reveal from chest 3); `EconomyService.openChest` (`economy_service.dart:245-285`) | 120+ coins + boosters | Remove coins; keep boosters, maybe add hearts/reveal |
| Daily reward | `daily_reward_table.dart:22-32`: days 1 (50 coins), 3 (100), 5 (150), 7 (chest + bonus 300 coins); `DailyRewardController.claim` (`daily_reward_controller.dart:42-93`) | 50/100/150/300 coins | Replace coin days with boosters/hearts/chest (issue 11 suggested table) |
| Lucky spots | `lib/features/map/domain/lucky_spots.dart` (30 coins; 60 every 10th section); `MapController.collectLuckySpot` (`map_controller.dart:296-316`) applyGrant coins + `luckySpotsFound` | 30/60 coins | Keep feature, change reward to booster/heart or remove Lucky Spots (decision #1) |
| Rewarded "double coins" | l10n `winDoubleCoins` (`app_en.arb:566-572`) still present; no code use found (legacy) | n/a | Remove key |
| Coin from chest reward dialog | `level_complete_page.dart` `_finishChestOpen` (lines ~222-262) shows `+${reward.coins}`, `coinBurst`, `coinsEarned` | displays coins | Remove coin burst/amount; show multi-item reward |
| `AppGameEvents.rewardClaimed(includesCoins)`, `coinsEarned` | `app_game_events.dart:178-186`; calls in daily/chest/map/level complete | coin SFX/jingle | Remove `coin` SFX per #9 decision |

## 3. Spent (sinks)

| Sink | Code | Amount today | Notes |
|---|---|---|---|
| Buy Undo | `EconomyService.buyBooster` (`economy_service.dart:120-139`) + `BoosterEmptyDialog` | 50 coins | Remove coin buy; zero-stock flow becomes green ad chip (#15) |
| Buy Clear Decoys | same | 80 coins | same |
| Buy Reveal | same | 80 coins | same |
| Refill hearts to full | `EconomyService.refillHeartsWithCoins` (`economy_service.dart:141-160`) + `NoHeartsDialog` | 90 coins | Replace with ad/unlimited per #10; remove button/price/key |
| `spendCoins` (`economy_service.dart:85-90`) | generic spend (negative guard) | — | Remove if no sink |

## 4. Shown (UI surface)

| Location | Use | Action |
|---|---|---|
| `lib/shared_widgets/indicators/coin_indicator.dart` | coin count pill with `CoinShape` | Remove or replace with applicable indicator |
| `lib/features/home/presentation/pages/home_page.dart:124` | Home top bar `CoinIndicator(value: profile.coins)` | Remove |
| `lib/features/shop/presentation/pages/shop_page.dart:217` | Shop header `CoinIndicator` | Remove |
| Map header (`level_map_page.dart` header) | shows lucky progress, not `CoinIndicator` (no coin indicator) | No coin widget; lucky counter remains if Lucky Spots kept |
| `lib/shared_widgets/dialogs/reward_dialog.dart` | `icon: coinOrStar` → `CoinShape(size:50)`, `coinBurst` Lottie fallback, `+N` text | Replace with multi-item layout (#11); remove `coinBurst` for coins |
| `lib/features/rewards/presentation/dialogs/daily_reward_dialog.dart` | `_iconFor` coinOrStar, `_rewardText` coins, `coinBurst` | Update table/text |
| `lib/features/game/presentation/pages/level_complete_page.dart` `_finishChestOpen` | `+${reward.coins}`, `coinBurst`, `includesCoins` | Show boosters/hearts items |
| `lib/features/game/presentation/dialogs/booster_empty_dialog.dart` | "Buy · N coins" button, prices | Delete with #15/#5 |
| `lib/shared_widgets/dialogs/no_hearts_dialog.dart:73,175,262` | `noHeartsRefill(90)` coins button, `refillHeartsWithCoins` | Replace per #10 |
| `lib/shared_widgets/purchases/purchase_feedback_host.dart` + `purchase_models` | `CoinsReward` → `+N coins` feedback | Remove CoinsReward branch |
| `lib/features/shop/presentation/widgets/product_art.dart` | coin pack art (shop coin packs) | Remove coin pack art or repurpose |
| `lib/features/shop/presentation/widgets/shop_item_card.dart:100` | `variant: spec.shopTab == ShopTab.coins ? ...` | Remove ShopTab.coins branch |
| `lib/shared_widgets/icons/app_icon.dart` `coinOrStar` used Settings Rate icon (`settings_page.dart:165`) | icon not coin-specific only | Rate icon may change per #19 |
| `lib/shared_widgets/purchases/restore_feedback.dart` | restore result count/toast (not coins) | No change |
| App icon/logo/reward etc. | coin shape decorative in `coin_indicator`/`reward_dialog`/maybe map lucky | Audit all `CoinShape`/`coinOrStar` references when removing |
| `lib/features/map/presentation/widgets/lucky_spot_widget.dart` + `level_map_page.dart:497` | lucky spots UI; `MapController.collectLuckySpot` `coinsEarned` + reward text | Change reward/event |

## 5. Sold (store catalog / purchases)

| Product ID | Type | Reward today | Code | Obsolete after #5? |
|---|---|---|---|---|
| `remove_ads` | non-consumable | RemoveAdsReward | `product_catalog.dart:64-70`, `PGS:37-43` switch | Keep |
| `coins_500` | consumable | CoinsReward(500) | `product_catalog.dart:72-79`, `PGS:39-41` | Obsolete |
| `coins_1500` | consumable | CoinsReward(1500) | `product_catalog.dart:80-88` | Obsolete |
| `coins_4000` | consumable | CoinsReward(4000) | `product_catalog.dart:89-96` | Obsolete |
| `booster_bundle` | consumable | undo 3, clear 2, reveal 2 | `product_catalog.dart:97-104` | Keep |
| `unlimited_hearts_24h` | consumable | 24 h unlimited hearts | `product_catalog.dart:105-111` | Keep |
| **Missing packs** | — | Clear Decoys pack, Reveal pack, Undo pack | not in catalog | **Add three ProductSpecs + grants + store IDs + l10n** |
| `ShopTab { coins, boosters, special }` | tabs | default `ShopTab.coins` (`shop_page.dart:47,59`) | `product_catalog.dart:7-12` | Remove coins tab; choose default tab (boosters) |
| Fake gateway (`lib/core/purchases/fake_purchase_gateway.dart`) | fake store | lists all kProductCatalog incl. coin packs | tests/goldens | Update fake catalog; old purchase IDs rejection tests |
| Store docs (`docs/purchases_setup_for_owner.md`) | product IDs/setup | includes coin packs | doc | Update to remaining six products, mark coin IDs obsolete, add new pack IDs |
| Store console (external) | old coin products | must be deactivated/left unused; existing consumables pending need policy | not in repo | Owner action; new products need IDs |

## 6. l10n keys (coins)

`lib/l10n/app_en.arb`: `shopTabCoins:237`, `shopCoins500Title:261`, `shopCoins500Sub:265`, `shopCoins1500Title:269`, `shopCoins1500Sub:273`, `shopCoins4000Title:277`, `shopCoins4000Sub:281`, `shopCoins1500PackSub:1029`, `shopCoins4000PackSub:1033`, `shopPriceCoins:317`, `shopRewardCoins:1049`, `winDoubleCoins:566`, `winDoubleCoinsSemantics:570`, `buttonBuyCoins:594`, `noHeartsRefill:{coins}` (~614), `coinsSemantics:930`, `addCoins:939`, `toastNotEnoughCoins:1021`, `rewardDayToday` mentions coins? (`rewardDayToday:378` "Day {day}, today, {amount} coins"), `settingsResetBody:181` mentions mock coins. Also stale `shopHintsTitle/Sub:285-290`, `shopClearTitle/Sub:293-298` (not coins but unused shop leftovers). Remove/replace coins keys; add new pack keys (`shopClearPackTitle/Sub`, etc.). No other locale files? Check `lib/l10n/` (generated/localizations) — update arb and regenerate.

## 7. Tests / goldens / docs touching coins

- **Grep hit 41 test files** (`test/` + `integration_test/`): economy (`test/profile/economy_service_test.dart`, profile migration/parse tests), shop (`test/shop/*`, `shop_coins` golden), rewards (`test/rewards/*`, daily/chest tests), hearts (`refillHeartsWithCoins` tests), pages (`level_complete`, golden `level_complete`, `daily_reward`, `home`, `coin_indicator`), map lucky (`test/map/lucky_spots_test.dart`, `map_controller_test.dart`, `map_lucky_widget_test.dart`), purchases (`test/purchases/*` fake catalog, grants, restore, coins pack), ads (`winDoubleCoins`?), persistence/integration (`test/pages/persistence_test.dart`, `integration_test/persistence_flow_test.dart`, `integration_test/rewards_flow_test.dart`), l10n tests (`test/l10n/*` referencing keys), dev gallery/level lab (`test/dev_gallery/*`), widget tests.
- Goldens with coin UI: `test/pages/goldens/home.png`, `shop_coins.png`, `level_complete.png`, `daily_reward.png`, `map_*`, `coin_indicator` tests; `test/ui/goldens` possible.
- Docs: `docs/save_schema.md`, `docs/hearts_and_economy_rules.md` (lines 42-64 coin prices/rewards), `docs/game_rules.md` (win/hint/coin-related), `docs/purchases_setup_for_owner.md`, `docs/ads_device_check.md` (no), `docs/audit/*`.

## 8. Removal size estimate

- **Large (L)**: profile model + parse/serialize + migration; EconomyService (~remove earn/spend/refill coin paths, change buy/grant/wins/chest); 4 reward/data tables; shop catalog/tabs/shop page/controller/art/feedback; coin indicator removal from Home/Shop; reward/dialog/no-hearts/booster-empty UI; ~18 l10n keys + new pack keys; new packs in catalog/purchase grant/fake gateway/store docs; ~41 test files + ~8 goldens; docs. Roughly 40–60 files touched, mostly mechanical deletions plus new pack wiring. Regeneration of levels is **not** involved.
- Schema impact: tolerant drop of `coins` and in-progress saved game unaffected; include in one schema v5 bump if new fields are added (hint inventory, rate prompt). Store product IDs are the main non-code work.
