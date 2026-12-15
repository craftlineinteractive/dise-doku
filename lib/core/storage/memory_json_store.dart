import 'dart:convert';

import 'json_store.dart';

/// In-memory [JsonStore] for tests and fakes.
class MemoryJsonStore implements JsonStore {
  MemoryJsonStore([Map<String, Map<String, dynamic>>? seed])
      : _data = {...?seed};

  final Map<String, Map<String, dynamic>> _data;

  /// When true, every write throws and leaves the old data untouched.
  bool failWrites = false;

  /// When true, every delete throws and leaves the old data untouched.
  bool failDeletes = false;

  /// Number of successful writes, for ordering tests.
  final List<String> writeLog = [];

  /// A deep copy of the document, as a file store would give.
  @override
  Future<Map<String, dynamic>?> read(String name) async {
    final doc = _data[name];
    if (doc == null) return null;
    try {
      return jsonDecode(jsonEncode(doc)) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String name, Map<String, dynamic> data) async {
    if (failWrites) throw StateError('write failed: $name');
    final copy = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
    _data[name] = copy;
    writeLog.add(name);
  }

  @override
  Future<void> delete(String name) async {
    if (failDeletes) throw StateError('delete failed: $name');
    _data.remove(name);
    writeLog.add('delete:$name');
  }
}
