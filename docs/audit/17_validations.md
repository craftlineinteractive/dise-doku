# 17 — Validation matrix

## 1. What I reported (shortened)

Create `docs/audit/validation_matrix.md`: every player action in the whole game against its preconditions and result today (OK / missing check / wrong). Cover at least engine actions (place, move, replace, remove, undo, hint, clear decoys, reveal, add moves) with game over, empty stock, locked or hint dice, no decoys, no hidden clue, unlimited vs limited moves; level start (hearts, levels 1–10 vs 11+, saved game of another level, locked levels from map, level > currentLevel, level 10001); leaving a level (home, back, restart, pause/kill) and what is saved/charged (heart), especially start + back without move must not cost; ad flows (consent denied, failed, finished after screen changed, double tap, rewards granted twice); purchase flows (already owned, double buy, pending, restore, adsRemoved, unlimited hearts stacking, obsolete coin packs); economy (negative stock, grant ids); daily reward (claim twice, clock changes); chest (open twice, pending count); settings (reset progress while purchase/ad in flight); level complete (Continue twice, back during finish animation); map (locked node taps, level beyond currentLevel); language change during dialogs; app lifecycle (pause during ad/purchase/drag). For every row give file and line of check or "no check". Mark each missing/wrong check as finding with severity.

## 2–4. Matrix location and evidence

The full matrix, with every row and file:line reference, is in **`docs/audit/validation_matrix.md`**. Level: **CODE-ONLY** (source read) plus **REPRODUCED** where noted (direct `/game/11` at 0 hearts, back navigation, hearts leave). No production edits.

## 3. Root cause (main gaps)

- Direct `/game/:level` bypasses `startLevelWithHeartGate` (`app_router.dart`; `level_start_gate.dart:15-39`).
- No started-level/leave heart charge (`game_page.dart:339-349`, `479-492`).
- Booster at 0 stock opens dialog instead of disabling; no session/ad race guard (`game_page.dart:364-421`, `15_zero_stock_boosters.md`).
- Map allows only `level <= currentLevel` nodes; direct route has no cap (`app_router.dart`, map node/controller; level 10001 repository behavior — see matrix).
- Some ad/purchase races lack a session token or double-open guard (`game_page.dart`, dialogs).
- `LoseDialog` countdown hard-coded; settings/tutorial/other items in `extra_findings.md`.

## 5. What the fix would need

Use the matrix as the checklist; add a shared start guard in the router/page, single in-flight guards for ads/purchases, session token checks after awaits, disabled invalid boosters, level range validation at repository/router, and tests for each missing check. Order in `fix_plan_proposal.md`.

## 6. Rules and validations

Every row in `validation_matrix.md` becomes OK (or explicitly accepted) after fixes; no negative stock, no double grant, no skipped heart gate, no double navigation, no phantom reward after leaving screen.

## 7. Tests to add

One widget/unit test per missing/wrong row (names listed in matrix); keep existing 1297 tests passing.

## 8. Risks and side effects

Strict guards can block legitimate resume/replay and change shop/purchase behavior; matrix marks decisions where rules are ambiguous.

## 9. Open questions

Any row marked "decision" requires the owner's rule (hearts started/leave, interstitials, purchase restore policy, obsolete coin packs).

## Evidence logs

- `screens/audit_back.log`, `screens/audit_hearts.log`, `screens/audit_tutorial.log`, `screens/audit_chest.log`, `screens/audit_levels.log`.
