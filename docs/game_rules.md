# DiceDoku — game rules

The rules the engine enforces today. Every switch below lives in
`lib/features/game/domain/models/rule_set.dart` (`RuleSet`). The defaults are
the rules the game ships with.

## Board

- The board is a grid of cells. Some positions are **holes**: no cell, no die.
- A cell holds at most one die, value 1 to 6.
- **Locked dice** are givens. They start on the board and cannot be moved or
  removed (`lockedDiceCanMove = false`).

## Clues

- A clue belongs to one **line**: a row (shown left or right) or a column
  (shown top or bottom).
- A clue carries a `LineConstraint`. Only `SumConstraint` exists today: the
  dice in the line must add up to the target.
- The **current sum** counts the dice in the line now, locked dice included,
  holes skipped. Decoys count too unless `decoysCountInSums = false`.
- A clue is **matched** when the constraint is satisfied.
  **Pending** means no die is on the line yet. **Mismatch** means at least one
  die is on the line but the constraint is not satisfied.
- A clue can be **hidden**: the tile shows "?" until a reveal booster flips it.
  Matching always uses the real target.
- **Under-target lines.** By default a partly filled line below its target is a
  mismatch and turns red (`underTargetShowsMismatch = true`). With the flag
  off, only a line that went past its target turns red; an under-target line
  stays neutral (pending) while the player builds the sum. The game screen and
  the level lab run with the flag off, so play stays calm; the engine default
  is the strict one.

## Level rules v2

The second set of level rules changes how a board is shaped and what the tray
holds. All six rules are data, not code paths: `RuleSet` and
`LevelDefinition` decide them.

- **R1 empty cells are normal.** A level is won the moment every clue is
  matched. Cells may stay empty and tray dice may stay unused. The engine never
  asks for a full board or an empty tray.
- **R2 the tray is a palette.** The tray shows the 2 to 4 distinct faces a level
  needs, not one die per placement. A stack with `count == null` is unlimited:
  the same value can be placed many times. A limited stack holds at least the
  solution's count. An unlimited stack is still read from old files, but no
  new level writes one.
- **R3 moves.** `LevelDefinition.moveLimit == null` means unlimited moves. The
  game screen shows an infinity chip. A level with a limit may be lost when the
  budget runs out; an unlimited level never is. `movesUsed` is still counted,
  and the star thresholds are the same for both kinds.
- **R4 decoys are retired.** New levels have no decoy stacks. The engine keeps
  the decoy flag and the clear decoys booster, and the samples still use one so
  the code stays tested.
- **R5 coverage.** Every playable cell sits on a quoted row or a quoted column.
  A cell with no clue on either line must be a hole.
- **R6 reachable clues.** A target is at most 18 and lies between the locked sum
  of its line and the locked sum plus the free cells times the biggest palette
  face.

Stars: 3 up to `par + 3` moves, 2 up to `ceil(par * 1.6) + 2`, else 1.

## Tray and dice

- The tray holds counts per face: value 2 x3 means three dice showing 2.
- A face whose dice are all placed keeps its slot: it shows a faded die and no
  count. Nothing is hidden or removed, because a placed die can come back and
  the slot fills up again. The other dice never move under the finger.
- **Decoy** dice are extra tray dice flagged as decoys. A decoy can be placed
  and counts in the sum like any die. "Clear decoys" removes every decoy from
  the tray and the board.

## Moves

- Each level has a move limit.
- Placing a die from the tray costs 1 move (`placementCostsMove`).
- Moving a placed die to another empty cell costs 1 (`moveCostsMove`).
- Returning a placed die to the tray costs 1 (`removalCostsMove`).
- Undo restores the previous state and the move count of that state
  (`undoRefundsMove`). The history keeps the last 200 snapshots (`undoLimit`).
- A rejected action costs nothing.

## Win and lose

- The level is **won** when every clue is matched. The status is checked after
  every action, so a win on the last move is a win, not a loss.
- The level is **lost** when no moves are left and it is not won
  (`loseWhenMovesRunOut`).
- After a win or a loss the engine refuses every action, undo included.

## Boosters

The engine performs the action only. The economy (spending a booster count)
stays outside the engine; the caller passes the counts.

- **Hint**: suggests a value from the stored solution for an empty cell, and
  only when the tray still holds that value. It changes no state.
- **Undo**: steps back one action.
- **Clear decoys**: removes every decoy. Costs no move.
- **Reveal**: flips one hidden clue. With `revealAllHidden = true` it flips
  all of them at once. Costs no move.

## Stars

`LevelScore.stars` gives 3 stars at par or better, 2 stars up to 25% over par,
otherwise 1 star. Coins are `20 + 20 x stars`.

## Assumptions to confirm

These are the rules as written above. Change them if the game should differ;
each one is a single flag or a single line in the engine.

1. Decoys count in the sum and must be cleared to win.
2. Undo is refused after a win or a loss.
3. A partly filled line that is under its target shows as **mismatch**, not
   pending. `RuleSet.underTargetShowsMismatch = false` flips this to neutral.
   The old mock showed it as pending.
4. Clear decoys and reveal cost no move, but an undo after them restores them.
5. A hint never moves a wrong die; it only suggests empty cells.
6. Stars compare moves used with par, where par is the number of dice the
   solution places.

## Extra moves after a loss

On a lost level with a move limit (levels 11 and up), the Lose dialog offers
`+3 moves (ad)` once per level attempt. A completed rewarded ad applies one
pure engine action `addMoves(state, 3)`: the board and tray stay as they were,
`movesLeft` becomes 3 (`bonusMoves` +3), the status returns to playing, and
the undo history is cleared so undo cannot walk back across the grant. A
restart or a new attempt offers it again. Levels 1 to 10 never show the
option because they cannot be lost. The refund also re-opens the attempt as
chargeable for a later leave (see `docs/hearts_and_economy_rules.md`).

## Attempts, leaving and restarting

- A level attempt **starts** when the engine accepts the first player action
  (place, move, replace, remove, undo, hint, clear decoys, reveal). A rejected
  action does not start it. Opening a level and going back is free.
- The attempt counters (`attemptId`, `actionsAccepted`, `heartCharged`) are
  stored in `game_in_progress.json`. An old save without them loads as
  started when it has a placed die, `movesUsed > 0` or old history, else not
  started; `heartCharged` defaults to false.
- Leaving a started attempt on level 11+ costs exactly 1 heart (Home button,
  system back, restart); levels 1 to 10 and unlimited hearts cost nothing.
  A charged leave deletes the saved game; the profile save is flushed first.
- A loss deducts 1 heart and marks the attempt charged in the same save; the
  saved game is deleted.
- App kill or process death is free: the saved game resumes with its counters
  and resuming never charges.
- One start gate (`StartDecision`: Allowed, NeedsHeart, NotUnlocked,
  AllLevelsDone) is the only way to enter `/game/:level`. A locked level or a
  level with 0 hearts and no saved game cannot start, including direct routes.
- At 0 hearts the lose dialog Retry becomes "Watch ad for a heart"; after the
  ad gives one heart, Retry starts the level at once through the start gate.
