import 'package:flutter/foundation.dart';

import '../../../../core/theme/app_durations.dart';
import '../../presentation/models/board_visual.dart';
import '../../presentation/models/clue_visual.dart';
import '../../presentation/models/die_visual.dart';
import '../../presentation/models/tray_visual.dart';

/// THROWAWAY demo state for `/dev/game-preview`.
///
/// It only moves view models around so the art can be felt: tap a tray slot,
/// tap a cell, watch the die land and the clue tiles react. There is no move
/// validation, no scoring and no undo — the real engine will replace this
/// class completely.
class DemoBoardController extends ChangeNotifier {
  DemoBoardController(this._board, this._tray) {
    _selectedSlot = _firstAvailableSlot(_tray, 0);
  }

  BoardVisual _board;
  TrayVisual _tray;
  int? _selectedSlot;

  // ignore: prefer_final_fields
  int _landTrigger = 0;
  int _revealTrigger = 0;
  int _moves = 24;
  (int, int)? _placedCell;
  (int, int)? _invalidCell;
  bool _disposed = false;

  BoardVisual get board => _board;
  TrayVisual get tray => _tray;
  int? get selectedSlot => _selectedSlot;
  int get landTrigger => _landTrigger;
  int get revealTrigger => _revealTrigger;
  int get moves => _moves;
  (int, int)? get placedCell => _placedCell;
  (int, int)? get invalidCell => _invalidCell;

  static int? _firstAvailableSlot(TrayVisual tray, int fallback) {
    for (var i = 0; i < tray.slots.length; i++) {
      if (!tray.slots[i].isUsedUp) return i;
    }
    return null;
  }

  void selectSlot(int index) {
    if (index < 0 || index >= _tray.slots.length) return;
    if (_tray.slots[index].isUsedUp) return;
    _selectedSlot = index;
    notifyListeners();
  }

  /// Demo placement: no validation beyond "cell is empty and a die is left".
  void placeAt(int row, int col) {
    final cell = _board.cellAt(row, col);
    if (cell.isHole) {
      _reject(row, col);
      return;
    }
    if (cell.die != null) {
      _reject(row, col);
      return;
    }

    final index = _selectedSlot ?? _firstAvailableSlot(_tray, 0);
    if (index == null) return;
    final slot = _tray.slots[index];
    if (slot.isUsedUp) return;

    final cells = [..._board.cells];
    cells[row * _board.cols + col] = cell.copyWith(
      die: DieVisual(value: slot.value),
    );

    final slots = [..._tray.slots];
    slots[index] = slot.copyWith(count: slot.count - 1);

    _board = BoardVisual(
      rows: _board.rows,
      cols: _board.cols,
      cells: cells,
      clues: _recalculate(cells, _board.clues),
    );
    _tray = TrayVisual(slots: slots);
    _selectedSlot = slots[index].isUsedUp
        ? _firstAvailableSlot(_tray, index)
        : index;

    _placedCell = (row, col);
    _invalidCell = null;
    _landTrigger++;
    if (_moves > 0) _moves--;
    notifyListeners();
  }

  /// Reveal booster: every hidden clue flips to its real sum.
  void revealHiddenClues() {
    final clues = [
      for (final clue in _board.clues)
        clue.state == ClueState.hidden
            ? clue.copyWith(state: ClueState.pending)
            : clue,
    ];
    _board = BoardVisual(
      rows: _board.rows,
      cols: _board.cols,
      cells: _board.cells,
      clues: _recalculate(_board.cells, clues),
    );
    _revealTrigger++;
    notifyListeners();
  }

  /// Clear-decoys booster: decoy dice vanish and clue sums drop.
  void clearDecoys() {
    final cells = [
      for (final cell in _board.cells)
        if (cell.die?.isDecoy ?? false) cell.copyWith(clearDie: true) else cell,
    ];
    _board = BoardVisual(
      rows: _board.rows,
      cols: _board.cols,
      cells: cells,
      clues: _recalculate(cells, _board.clues),
    );
    notifyListeners();
  }

  void load(BoardVisual board, TrayVisual tray) {
    _board = board;
    _tray = tray;
    _selectedSlot = _firstAvailableSlot(tray, 0);
    _moves = 24;
    _placedCell = null;
    _invalidCell = null;
    _landTrigger = 0;
    _revealTrigger = 0;
    notifyListeners();
  }

  void _reject(int row, int col) {
    _invalidCell = (row, col);
    notifyListeners();
    Future<void>.delayed(AppDurations.slow * 2, () {
      if (_disposed) return;
      if (_invalidCell == (row, col)) {
        _invalidCell = null;
        notifyListeners();
      }
    });
  }

  List<ClueVisual> _recalculate(
    List<BoardCellVisual> cells,
    List<ClueVisual> clues,
  ) {
    return [
      for (final clue in clues)
        if (clue.state == ClueState.hidden) clue else _clueWithSum(clue, cells),
    ];
  }

  ClueVisual _clueWithSum(ClueVisual clue, List<BoardCellVisual> cells) {
    var sum = 0;
    final isRow = clue.side == ClueSide.left || clue.side == ClueSide.right;
    if (isRow) {
      for (var col = 0; col < _board.cols; col++) {
        sum += _value(cells[clue.lineIndex * _board.cols + col]);
      }
    } else {
      for (var row = 0; row < _board.rows; row++) {
        sum += _value(cells[row * _board.cols + clue.lineIndex]);
      }
    }

    final state = sum == 0
        ? ClueState.pending
        : sum == clue.target
        ? ClueState.matched
        : sum > clue.target
        ? ClueState.mismatch
        : ClueState.pending;

    return clue.copyWith(current: sum, state: state);
  }

  int _value(BoardCellVisual cell) {
    final die = cell.die;
    if (die == null || die.isDecoy) return 0;
    return die.value;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
