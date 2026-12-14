import '../domain/domain.dart';
import '../presentation/models/board_visual.dart';
import '../presentation/models/clue_visual.dart' as ui;
import '../presentation/models/die_visual.dart';
import '../presentation/models/tray_visual.dart';

/// Everything the game screen draws, built from one [GameState].
class GameViewData {
  const GameViewData({
    required this.board,
    required this.tray,
    required this.movesLeft,
    required this.canUndo,
    required this.hasDecoys,
    required this.hasHiddenClues,
  });

  final BoardVisual board;
  final TrayVisual tray;

  /// Moves left, or null when the level has unlimited moves.
  final int? movesLeft;

  bool get isUnlimitedMoves => movesLeft == null;

  /// Booster-ready flags. The counts stay in the player mock.
  final bool canUndo;
  final bool hasDecoys;
  final bool hasHiddenClues;
}

/// Maps the domain onto the existing flat view models. Pure: the same input
/// always gives the same output, and it never touches Flutter.
abstract final class GameStateMapper {
  static GameViewData map(
    GameState game,
    List<ClueStatus> clues, {
    Position? hintCell,
  }) {
    final level = game.level;
    final cells = <BoardCellVisual>[];
    for (var row = 0; row < level.rows; row++) {
      for (var col = 0; col < level.cols; col++) {
        final position = Position(row, col);
        if (level.isHole(position)) {
          cells.add(BoardCellVisual.hole(row: row, col: col));
          continue;
        }
        final die = game.dieAt(position);
        cells.add(
          BoardCellVisual(
            row: row,
            col: col,
            die: die == null
                ? null
                : DieVisual(
                    value: die.value.value,
                    // A decoy looks exactly like a normal die: the player only
                    // learns it from the sums.
                    kind: die.isLocked
                        ? DieKind.locked
                        : die.isHint
                        ? DieKind.hint
                        : DieKind.normal,
                  ),
            isHint: hintCell == position,
          ),
        );
      }
    }

    return GameViewData(
      board: BoardVisual(
        rows: level.rows,
        cols: level.cols,
        cells: List.unmodifiable(cells),
        clues: List.unmodifiable([for (final status in clues) _clue(status)]),
      ),
      tray: _tray(game),
      movesLeft: game.movesLeft,
      canUndo: game.canUndo,
      hasDecoys: game.hasDecoys,
      hasHiddenClues: game.hasHiddenClues,
    );
  }

  /// Every stack of the level keeps its slot, in palette order. A stack with
  /// no dice left stays on the tray as a faded die and no count: the player
  /// can send a placed die back, and the slot fills up again. Hiding a slot
  /// would move the other dice under the finger, so nothing is hidden.
  static TrayVisual _tray(GameState game) => TrayVisual(
    slots: List.unmodifiable([
      for (final stack in game.tray)
        TraySlotVisual(
          value: stack.value.value,
          count: stack.count,
          isDecoy: stack.isDecoy,
        ),
    ]),
  );

  static ui.ClueVisual _clue(ClueStatus status) => ui.ClueVisual(
    side: _side(status.clue.side),
    lineIndex: status.clue.lineIndex,
    target: status.target ?? 0,
    current: status.current,
    state: _state(status),
  );

  static ui.ClueSide _side(ClueSide side) => switch (side) {
    ClueSide.top => ui.ClueSide.top,
    ClueSide.bottom => ui.ClueSide.bottom,
    ClueSide.left => ui.ClueSide.left,
    ClueSide.right => ui.ClueSide.right,
  };

  static ui.ClueState _state(ClueStatus status) {
    if (status.isHidden) return ui.ClueState.hidden;
    return switch (status.progress) {
      ClueProgress.matched => ui.ClueState.matched,
      ClueProgress.mismatch => ui.ClueState.mismatch,
      ClueProgress.pending => ui.ClueState.pending,
    };
  }
}
