import 'dart:async';

import '../config/game_economy_config.dart';
import 'json_store.dart';

/// One writer for every store write: debounced, serialized, flushable.
///
/// A scheduled write for the same name replaces the older pending one. A
/// delete is stored as a null value. [flushNow] cancels the debounce timer and
/// waits until every pending operation is on disk.
class WriteQueue {
  WriteQueue(this._store, {this.debounce = GameEconomyConfig.writeDebounce});

  final JsonStore _store;
  final Duration debounce;

  final Map<String, Map<String, dynamic>?> _pending = {};
  Timer? _timer;
  Future<void> _tail = Future<void>.value();

  bool get hasPending => _pending.isNotEmpty;

  /// Schedules a debounced write of [data] under [name].
  void scheduleWrite(String name, Map<String, dynamic> data) {
    _pending[name] = data;
    _rearm();
  }

  /// Schedules a debounced delete of [name].
  void scheduleDelete(String name) {
    _pending[name] = null;
    _rearm();
  }

  /// Writes [data] now, behind anything already queued.
  Future<void> writeNow(String name, Map<String, dynamic> data) {
    _pending[name] = data;
    return flushNow();
  }

  /// Deletes [name] now, behind anything already queued.
  Future<void> deleteNow(String name) {
    _pending[name] = null;
    return flushNow();
  }

  void _rearm() {
    _timer?.cancel();
    _timer = Timer(debounce, _startPending);
  }

  void _startPending() {
    _timer?.cancel();
    _timer = null;
    if (_pending.isEmpty) return;
    final batch = Map<String, Map<String, dynamic>?>.of(_pending);
    _pending.clear();
    for (final entry in batch.entries) {
      _tail = _tail.then((_) async {
        try {
          if (entry.value == null) {
            await _store.delete(entry.key);
          } else {
            await _store.write(entry.key, entry.value!);
          }
        } catch (_) {
          // A failed write is retried by the next save of the same data.
        }
      });
    }
  }

  /// Flushes every pending write and delete without waiting for the debounce.
  Future<void> flushNow() {
    _startPending();
    return _tail;
  }

  /// Cancels timers and flushes what is pending.
  Future<void> dispose() async {
    _timer?.cancel();
    _timer = null;
    await flushNow();
  }
}
