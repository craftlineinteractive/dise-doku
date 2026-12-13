# Translation glossary

One word per term in every language. Keep game text short: a button label is
one or two words, a toast is one short sentence.

| Term | English key | Note |
|------|-------------|------|
| Hint | `boosterHint` | The booster that points at a die. A noun, not a verb. |
| Undo | `boosterUndo` | Take the last move back. |
| Clear Decoys | `boosterClearDecoys` | The action, not the dice. Two words at most where the language allows. |
| Reveal | `boosterReveal` | Shows a hidden clue. |
| Moves | `gameMovesCaption` | The budget, always a plural noun. |
| Level | `commonLevelTitle` | "Level 9" - keep the number as a separate placeholder. |
| Hearts | `gameHeartsLeft` | The retry currency. |
| Coins | `coinsSemantics` | The soft currency. |
| Daily reward | `rewardDailyTitle` | The 7-day calendar. |
| Shop | `shopTitle` | The store page. |
| Remove ads | `shopNoAdsTitle` | The purchase. |
| Play | `homePlay` | The big home button. Say it as a shout only if the language allows. |
| Next level | `winNextLevel` | The button after a win. |
| Retry | `loseRetry` | The button after a loss. |
| Restart | `gameRestartConfirm` | Start the same level again. |
| Locked | `dieLocked` | A die that cannot move. Also used on day cells. |
| Matched | `clueRowMatched` | The line sum equals its target. |
| Over target / under target | `clueRowOver`, `clueRowUnder` | The two wrong directions. |

Rules:

- Never translate the app name, the numbers on dice and clue tiles, or prices
  that come from the store.
- Never concatenate translated parts. Use one key with placeholders.
- Every language keeps Western digits (0-9), including Arabic, Persian, Urdu,
  Hindi and Bengali.
- Keep the tone calm and friendly. No exclamation marks except in the level
  complete title.
