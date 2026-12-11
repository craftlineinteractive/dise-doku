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

## Tray and dice

- The tray holds counts per face: value 2 x3 means three dice showing 2.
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
