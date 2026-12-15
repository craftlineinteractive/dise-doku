import 'dart:convert';
import 'dart:io';

import '../config/game_economy_config.dart';
import 'json_store.dart';

/// File-backed [JsonStore] in one folder.
///
/// Writes are atomic: `name.tmp`, flush, then the old good file becomes
/// `name.bak` and `name.tmp` is renamed over `name.json`. A missing or corrupt
/// main file falls back to `.bak`; a corrupt file is moved to
/// `name.corrupt.<millis>` (at most 3 kept). It never throws.
class FileJsonStore implements JsonStore {
  FileJsonStore(this.directory);

  final Directory directory;

  File _file(String name, String suffix) =>
      File('${directory.path}/$name.$suffix');

  @override
  Future<Map<String, dynamic>?> read(String name) async {
    try {
      final main = _file(name, 'json');
      if (await main.exists()) {
        final data = await _tryParse(main);
        if (data != null) return data;
        await _quarantine(main, name);
      }
      final bak = _file(name, 'bak');
      if (await bak.exists()) {
        final data = await _tryParse(bak);
        if (data != null) return data;
        await _quarantine(bak, name);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> _tryParse(File file) async {
    try {
      final raw = await file.readAsString();
      final value = jsonDecode(raw);
      if (value is Map<String, dynamic>) return value;
      if (value is Map) return Map<String, dynamic>.from(value);
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _quarantine(File file, String name) async {
    try {
      final stamp = DateTime.now().millisecondsSinceEpoch;
      await file.rename('${directory.path}/$name.corrupt.$stamp');
      await _pruneCorrupt(name);
    } catch (_) {
      // Never crash on a bad file.
    }
  }

  Future<void> _pruneCorrupt(String name) async {
    final prefix = '$name.corrupt.';
    final files = <File>[];
    for (final entity in directory.listSync()) {
      if (entity is File && entity.uri.pathSegments.last.startsWith(prefix)) {
        files.add(entity);
      }
    }
    files.sort(
      (a, b) => a.path.compareTo(b.path),
    );
    while (files.length > GameEconomyConfig.maxCorruptFilesKept) {
      try {
        await files.removeAt(0).delete();
      } catch (_) {
        break;
      }
    }
  }

  @override
  Future<void> write(String name, Map<String, dynamic> data) async {
    await directory.create(recursive: true);
    final main = _file(name, 'json');
    final bak = _file(name, 'bak');
    final tmp = _file(name, 'tmp');

    // Write the new document to the temp file first. A failed write leaves
    // the old main file and its backup untouched.
    final handle = await tmp.open(mode: FileMode.write);
    try {
      await handle.writeString(jsonEncode(data));
      await handle.flush();
    } finally {
      await handle.close();
    }

    // The old good file becomes the backup before the new one lands.
    if (await main.exists() && await _tryParse(main) != null) {
      if (await bak.exists()) await bak.delete();
      await main.copy(bak.path);
    }
    if (await main.exists()) await main.delete();
    await tmp.rename(main.path);
  }

  @override
  Future<void> delete(String name) async {
    for (final suffix in const ['json', 'bak', 'tmp']) {
      final file = _file(name, suffix);
      if (await file.exists()) await file.delete();
    }
  }
}
