# 18 — Interstitial frequency

## 1. What I reported (shortened)

I want an interstitial after EVERY completed level from level 11, never in levels 1–10. Today's rules: minimum level 5, 3 completed levels since last, 180 s gap, 5-min install grace, 8/day. Describe what changes; list exact condition code; warn about store and retention risks (Google policies on ad frequency/accidental clicks, first-session experience) in a short paragraph; put the question in `conflicts_and_decisions.md` ("every level, or every second level, or time gap"). Also check what happens with Continue vs Home, when ad not loaded, and ads removed.

## 2. Current behavior

- **Config** (`lib/core/ads/ads_config.dart:16-23`):
  - `interstitialMinLevel = 5`
  - `interstitialMinCompletedSince = 3`
  - `interstitialMinGap = 180 s`
  - `interstitialInstallGrace = 5 min`
  - `interstitialDailyCap = 8`
- **Policy** (`lib/core/ads/interstitial_policy.dart:6-49`): `shouldShowInterstitial` returns false if any:
  1. `!adsAllowed || !adReady` (ads removed/consent denied/no fill → no show);
  2. `level < 5`;
  3. `completedSinceLast < 3`;
  4. `firstLaunchUtc == null` or time since first launch < 5 min;
  5. today's count (if date matches) ≥ 8;
  6. now − lastInterstitial < 180 s;
  7. now − lastRewardedEnded < 180 s (rewarded/ad cooldown shared).
  Otherwise true.
- **Counter updates**: `EconomyService.completeLevel` increments `completedSinceInterstitial` on every completion including replays (`economy_service.dart:220, 237`); `recordInterstitial(now)` updates `lastInterstitialUtcMillis`, `interstitialsToday`/date via profile controller (`level_complete_page.dart:168`, `profile_controller.dart`).
- **Trigger point**: only `LevelCompletePage._leave` (`level_complete_page.dart:141-176`), called by Continue (`_continue` → `_leave(toHome:false, next: next)`), Home (`_home` → `_leave(toHome:true)`), and system back (`PopScope` → `_home`). It is **not** called when Continue at 0 hearts opens `NoHeartsDialog` first (interstitial skipped for that completion path). The ad shows before navigation; if it throws, navigation still continues. If show path ran, `recordInterstitial` runs; if not ready and ads allowed, it calls `service.preload()` and navigates.
- **Continue vs Home**: identical interstitial decision for both; one interstitial at most per leave. Back follows Home path.
- **Reward order**: Level Complete reward (win coins etc.) is granted on `GamePage._handleWin` before navigating to Level Complete; chest is opened on the complete screen; interstitial shows on leaving complete.
- **Frequency vs request**: for level 11 completion with default fresh profile: `level=11 ≥5` passes; `completedSinceLast` is 1 (<3) → **no interstitial** after level 11 unless 3 completions happened since last interstitial. Once 3 completions accumulate, level ≥5 shows one (subject to 180 s gap, install grace, daily cap). Levels 1–4 never show (`level < minLevel`), but the request says never 1–10, so current minimum is 5, not 11. A player can see interstitials on levels 5–10 today.

## 3. Root cause

`AdsConfig.interstitialMinLevel = 5` and `interstitialMinCompletedSince = 3` (`ads_config.dart:17-18`) with gap/grace/cap checks in `interstitial_policy.dart:21-48` implement a conservative frequency policy, not "every completed level from 11, never 1–10". Changing it requires config/policy edits and re-checking tests (`test/ads/*`).

## 4. Evidence

- Level: **CODE-ONLY** (existing ads tests in baseline 1297 pass; no new timing probe needed/runnable for real SDK because emulator integration build failed: `screens/audit_banner_it.log`).
- Existing docs: `docs/ads_device_check.md` (real-SDK interstitial loaded in earlier smoke), `docs/reference/ads_interstitial.png`; `progress.md` describes interstitial policy.
- No counts on device; exact code lines above.

### Exact condition change needed for "every completed level from 11, never 1–10"

- Set minimum level **11** (replace `AdsConfig.interstitialMinLevel = 5`).
- Remove/relax `completedSinceLast < 3` (set to 1 or bypass) so a completion at level ≥11 can show an interstitial on each leave.
- Decide keep/remove `interstitialMinGap = 180 s`, install grace 5 min, daily cap 8. "Every completed level" conflicts with all three (e.g. two quick levels < 180 s apart, first 5 min after install, more than 8 in a day). Keep cap/grace? Owner decision.
- Keep `!adsAllowed || !adReady` (no ad when removed/not loaded) and `lastRewardedEnded` gap (or shorten) to avoid back-to-back ad after a rewarded ad.

## 5. What the fix would need

- Chosen frequency model (decision below): every level from 11 vs every 2nd/3rd vs time gap. Update `AdsConfig` constants and `shouldShowInterstitial`; keep pure function tests.
- Ensure first 1–10 never show regardless of completedSinceLast (set minLevel 11; keep section-1 prefix easy).
- Decide interaction with NoHeartsDialog path: currently Continue at 0 hearts opens heart dialog and skips interstitial even though the level was completed. Define whether the interstitial shows after heart recovery/start or is skipped; recommendation: skip when Continue opens NoHeartsDialog (don't stack ad + heart wall + next level ad).
- Decide interaction with hard-level banner (#16): leaving level 30 (hard branch?) to 31 (hard) could show interstitial then HARD banner; coordinate timing to avoid back-to-back interruption.
- Record interstitial only after actual show; keep `recordInterstitial` single call; guard `_leaving`.
- Update `docs/ads_plan.md`/device docs and any settings/test docs. No other ads code (banner/rewarded) changes.

## 6. Rules and validations

- Levels 1–10 completed: never show interstitial (including replays, Continue/Home/back).
- Level ≥11 completed: per chosen rule, show at most one interstitial on leaving complete; not shown when ads removed, consent denied, ad not ready, or chosen gap/cap blocks it.
- Continue and Home use the same decision; back uses Home path; NoHeartsDialog path follows chosen rule.
- Record interstitial timestamp/count only after show; double tap/back does not double show; daily count resets by local date.
- If ad not loaded: navigate immediately, trigger preload, no crash.
- No interstitial on splash/launch or before level start; rewarded gap rule does not cause accidental show right after a rewarded ad (unless removed by decision).

## 7. Tests to add

- Pure policy tests for boundaries: levels 10/11, first completion after install (<5 min vs ≥), gap 179/180 s (or new value), daily cap 7/8, `completedSince` under new rule, `adsAllowed=false`, `adReady=false`, `lastRewardedEnded` gap.
- Widget tests: Level Complete Continue/Home/back at level 10 and 11 with fake interstitial service (show count, navigation); adsRemoved; not-ready preload call; Continue at 0 hearts path; double leave.
- Regression: existing interstitial tests updated intentionally.

## 8. Risks and side effects

- **Store policy**: Google Play/AdMob policies expect ads not to be disruptive, not placed to cause accidental clicks, and frequency managed; "every completed level" (2 interstitials in 30 seconds for fast easy levels) raises invalid-traffic/accidental-click risk and poor ratings. Ads must never be disguised as game UI or placed right next to interactive controls (interstitial close button vs Continue). Owner should check current AdMob/Play policies before launch.
- **Retention**: first-session experience suffers if an ad appears after each level; new players at level 11 (still learning) may churn. A 3-completion gap or 2-level cadence is safer.
- Existing tests expect minLevel 5/minCompleted 3; many need updates; device check should re-run when emulator build is fixed.
- Daily cap/grace removal may increase ad impressions and store scrutiny; retaining cap/grace contradicts literal "every level".
- Interstitial after reward ad gap: removing it can cause rewarded ad → finish → interstitial back-to-back, worst UX/policy risk.

## 9. Open questions

- Choose frequency: (A) every completed level from 11, no gap/cap/grace; (B) every 2nd completed level from 11 with 90–120 s gap; (C) every level from 11 but keep 5-min install grace, 90–180 s min gap and daily cap (recommended). Put in conflicts file.
- Keep `lastRewardedEnded` gap? Recommendation: yes, keep 180 s (or 60 s minimum) so two ads never appear back-to-back.
- Show interstitial on the Continue→NoHeartsDialog path after the player recovers? Recommendation: skip it for that leave.
