# 05 — Coins removal

## 1. What I reported (shortened)

I want coins removed from the game. Only these purchases stay: Remove Ads, Unlimited hearts, Booster bundle, Clear Decoys pack, Reveal pack, Undo pack. Produce `coin_usage_map.md` listing EVERY use of coins. For each coin source (win, chest, daily reward, lucky spots) say what it should become (decision for me with suggestion, e.g. boosters or hearts). Estimate removal size.

## 2. Current behavior

Full inventory and per-file lines are in `coin_usage_map.md`. Summary:

- **Profile/economy**: `PlayerProfile.coins` default `GameEconomyConfig.starterCoins = 100` (`player_profile.dart:367`, `game_economy_config.dart:6`); JSON key `'coins'`; grant ledger `recentGrants`; `EconomyService` methods `earnCoins`, `spendCoins`, `buyBooster`, `refillHeartsWithCoins`, `applyGrant(coins:)`, `completeLevel`, `openChest`.
- **Prices**: Undo 50, Clear Decoys 80, Reveal 80, heart full refill 90 (`game_economy_config.dart:14-22`). Hint inventory is retired.
- **Coin sources**: first-time level win `LevelScore.coins = 20 + 20*stars` (`level_score.dart`); chest `100 + 20*chestNumber`; daily coins days 1/3/5/7 (50/100/150/300 bonus); lucky spots 30 (60 every 10th section).
- **Shop/purchases**: `ShopTab { coins, boosters, special }`; catalog `remove_ads`, `coins_500`, `coins_1500`, `coins_4000`, `booster_bundle`, `unlimited_hearts_24h` (`product_catalog.dart:64-112`). Default shop tab is Coins (`shop_page.dart:47,59`). Coin packs are `CoinsReward` in `purchase_grant_service.dart:39-41`.
- **UI**: `CoinIndicator` on Home (`home_page.dart:124`) and Shop header (`shop_page.dart:217`); no coin indicator on Map header (it shows lucky progress). Reward dialogs with `icon: coinOrStar`/`coinBurst`; `CoinsReward` feedback; booster empty dialog "Buy · N coins"; NoHeartsDialog 90-coin refill; shop coin pack art.
- **l10n**: `shopTabCoins`, `shopCoins500/1500/4000Title/Sub`, `shopCoins1500PackSub`, `shopCoins4000PackSub`, `shopPriceCoins`, `winDoubleCoins`, `winDoubleCoinsSemantics`, `buttonBuyCoins`, `coinsSemantics`, `addCoins`, `toastNotEnoughCoins`, `shopRewardCoins`; unused legacy `shopHintsTitle/Sub`, `shopClearTitle/Sub`; `shopHeartsSub` says "7 days of retries" while product is 24 h.
- **Tests/goldens/docs**: 41 test files mention coins; goldens include home, shop_coins, level_complete, daily_reward, coin_indicator; docs `save_schema.md`, `hearts_and_economy_rules.md`, `game_rules.md`, `purchases_setup_for_owner.md`.

## 3. Root cause

Coins are a first-class currency built into the profile schema, economy service, every reward controller, store catalog, UI and tests. Removing them requires replacing every coin reward and payment path, not hiding a widget.

## 4. Evidence

- Level: **CODE-ONLY** (grep and source reads); no new runtime tests. Full lines: `coin_usage_map.md`.
- `docs/reference/purchases_shop_coins.png`, `screens/shop_coins_golden.png`, `screens/home_golden_420x900.png`.

## 5. What the fix would need

- Decision first: what replaces coin rewards on days 1/3/5/7, win, chest and lucky spots; whether booster/heart refill costs become free, ad-gated or removed; whether saved coins are dropped or converted.
- Remove `coins` from `PlayerProfile` JSON and migration (keep tolerant read of old key so old saves load; drop or convert value once). No schema bump needed if tolerant read drops it, else include in one schema v5 bump with #19.
- Remove `earnCoins`, `spendCoins`, `refillHeartsWithCoins`, coin price constants, coin parts of `applyGrant`; simplify `buyBooster` to a non-coin acquisition (rewarded ad or removed buy button); remove coin fields from `LevelScore`, `ChestReward`, `DailyRewardEntry`, lucky-spot reward.
- Update store catalog: delete `coins_500/1500/4000` and `CoinsReward`; add `clear_decoys_pack`, `reveal_pack`, `undo_pack` ProductSpecs (ids, amounts, l10n keys) and grant mapping; remove `ShopTab.coins` and default to boosters/special; delete coin pack l10n/art/tests; update store product ID list/docs and legacy product handling for old purchases.
- Remove CoinIndicator from Home/Shop and coin UI in reward/booster/heart dialogs; rewrite reward text to show multi-item rewards (links #11); update heart refill UI (issue 10).
- Update tests/goldens/docs and `testProfile` defaults.

## 6. Rules and validations

- No coin symbol, text, field or price reachable in UI or save; old saves with `coins` load without error and do not crash.
- Every remaining purchase in the catalog maps to one grant (Remove Ads, Unlimited hearts 24 h, Booster bundle, Clear/Reveal/Undo packs); already-owned/double-purchase idempotency still works through purchase id grants.
- Booster acquisition at zero stock, daily reward, chest and win still grant the decided non-coin rewards exactly once.
- No old coin pack product IDs appear in store setup docs/tests except a documented "obsolete" note.

## 7. Tests to add

- Profile parse test: old save with `coins` loads and drops/converts it; round-trip has no coins key.
- Catalog test: only six remaining products; each grants expected items; obsolete `coins_*` ids are rejected/ignored safely.
- Reward tests for new daily/chest/win/lucky rewards; no negative stock, grant ids idempotent.
- Shop widget test: no Coins tab; all remaining products visible and buyable; goldens updated.

## 8. Risks and side effects

- Store: existing coin pack products in Play Console/App Store become obsolete; removing in-app purchase options is allowed, but existing consumables need a plan. Store setup doc must be updated.
- Players with saved coins: dropping them silently may upset testers; conversion or one-time grant should be decided.
- `recentGrants` ids already used for coin grants stay in old saves; tolerant parse needed.
- Many tests/goldens reference coins; large diff and many golden updates.

## 9. Open questions

- Where should coin rewards go? See `conflicts_and_decisions.md` (decision 1). Recommendation: win/chest/daily/lucky replace coins with boosters/hearts/chest; no soft currency.
- What happens to saved coins? Recommendation: silently drop with tolerant load (pre-launch testers only).
- Should three new packs be consumable with fixed amounts (e.g. Clear Decoys ×3, Reveal ×3, Undo ×5)? Recommendation: yes.
