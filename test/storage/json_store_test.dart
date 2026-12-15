import 'dart:convert';
import 'dart:io';

import 'package:disedoku/core/storage/file_json_store.dart';
import 'package:disedoku/core/storage/json_store.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/core/storage/write_queue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MemoryJsonStore', () {
    test('reads a copy and keeps writes until a failure', () async {
      final store = MemoryJsonStore();
      expect(await store.read('a'), isNull);
      await store.write('a', {'x': 1});
      final read = await store.read('a');
      expect(read, {'x': 1});
      read!['x'] = 2;
      expect(await store.read('a'), {'x': 1}, reason: 'returns a copy');
    });

    test('failure switch leaves the old data in place', () async {
      final store = MemoryJsonStore();
      await store.write('profile', {'coins': 100});
      store.failWrites = true;
      await expectLater(store.write('profile', {'coins': 0}), throwsStateError);
      expect(await store.read('profile'), {'coins': 100});
    });

    test('delete removes the document', () async {
      final store = MemoryJsonStore();
      await store.write('g', {'a': 1});
      await store.delete('g');
      expect(await store.read('g'), isNull);
    });
  });

  group('FileJsonStore', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('dicedoku_store_');
    });

    tearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    test('writes and reads a document', () async {
      final store = FileJsonStore(dir);
      await store.write('profile', {'coins': 10});
      expect(await store.read('profile'), {'coins': 10});
      expect(File('${dir.path}/profile.json').existsSync(), isTrue);
      expect(File('${dir.path}/profile.tmp').existsSync(), isFalse);
    });

    test('a failed write keeps the old file and its backup', () async {
      final store = FileJsonStore(dir);
      await store.write('profile', {'coins': 10});
      await store.write('profile', {'coins': 20});
      // Make the temp path unwritable: a directory with the tmp name.
      Directory('${dir.path}/profile.tmp').createSync();
      await expectLater(store.write('profile', {'coins': 30}), throwsA(anything));
      expect(await store.read('profile'), {'coins': 20});
      expect(
        jsonDecode(File('${dir.path}/profile.bak').readAsStringSync()),
        {'coins': 10},
      );
    });

    test('keeps the previous good file as .bak', () async {
      final store = FileJsonStore(dir);
      await store.write('profile', {'coins': 1});
      await store.write('profile', {'coins': 2});
      await store.write('profile', {'coins': 3});
      final bak = File('${dir.path}/profile.bak');
      expect(jsonDecode(bak.readAsStringSync()), {'coins': 2});
    });

    test('reads .bak when the main file is missing', () async {
      final store = FileJsonStore(dir);
      await store.write('profile', {'coins': 1});
      await store.write('profile', {'coins': 2});
      await File('${dir.path}/profile.json').delete();
      expect(await store.read('profile'), {'coins': 1});
    });

    test('a corrupt main file is quarantined and .bak is used', () async {
      final store = FileJsonStore(dir);
      await store.write('profile', {'coins': 1});
      await store.write('profile', {'coins': 2});
      await File('${dir.path}/profile.json').writeAsString('{broken');
      expect(await store.read('profile'), {'coins': 1});
      final corrupt = dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.contains('profile.corrupt.'))
          .toList();
      expect(corrupt, hasLength(1));
      expect(File('${dir.path}/profile.json').existsSync(), isFalse);
    });

    test('a corrupt file with no backup returns null and keeps 3 at most',
        () async {
      final store = FileJsonStore(dir);
      for (var i = 0; i < 5; i++) {
        File('${dir.path}/profile.json').writeAsStringSync('{bad$i');
        // Wait a millisecond so the quarantine timestamps differ.
        await Future<void>.delayed(const Duration(milliseconds: 2));
        expect(await store.read('profile'), isNull);
      }
      final corrupt = dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.contains('profile.corrupt.'))
          .toList();
      expect(corrupt.length, lessThanOrEqualTo(3));
    });

    test('an invalid document never throws', () async {
      final store = FileJsonStore(dir);
      await File('${dir.path}/profile.json').writeAsString('[1,2,3]');
      expect(await store.read('profile'), isNull);
    });

    test('delete removes main, bak and tmp', () async {
      final store = FileJsonStore(dir);
      await store.write('game_in_progress', {'level': 1});
      await store.write('game_in_progress', {'level': 2});
      await store.delete('game_in_progress');
      expect(await store.read('game_in_progress'), isNull);
      expect(File('${dir.path}/game_in_progress.bak').existsSync(), isFalse);
    });
  });

  group('WriteQueue', () {
    test('debounces writes to one per name', () async {
      final store = MemoryJsonStore();
      final queue = WriteQueue(
        store,
        debounce: const Duration(milliseconds: 40),
      );
      queue.scheduleWrite('profile', {'coins': 1});
      queue.scheduleWrite('profile', {'coins': 2});
      queue.scheduleWrite('profile', {'coins': 3});
      expect(store.writeLog, isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 90));
      expect(store.writeLog, ['profile']);
      expect(await store.read('profile'), {'coins': 3});
    });

    test('flushNow writes at once without waiting for the debounce', () async {
      final store = MemoryJsonStore();
      final queue = WriteQueue(
        store,
        debounce: const Duration(seconds: 30),
      );
      queue.scheduleWrite('profile', {'coins': 5});
      await queue.flushNow();
      expect(await store.read('profile'), {'coins': 5});
      expect(queue.hasPending, isFalse);
    });

    test('serializes writes in order and waits for slow stores', () async {
      final store = _SlowStore();
      final queue = WriteQueue(store, debounce: const Duration(seconds: 30));
      queue.scheduleWrite('a', {'n': 1});
      queue.scheduleWrite('b', {'n': 2});
      await queue.flushNow();
      expect(store.log, ['write a', 'write b']);
      queue.scheduleDelete('a');
      queue.scheduleWrite('c', {'n': 3});
      await queue.flushNow();
      expect(store.log, ['write a', 'write b', 'delete a', 'write c']);
    });

    test('a failed write does not stop later writes', () async {
      final store = MemoryJsonStore();
      final queue = WriteQueue(store, debounce: const Duration(seconds: 30));
      store.failWrites = true;
      queue.scheduleWrite('a', {'x': 1});
      await queue.flushNow();
      store.failWrites = false;
      queue.scheduleWrite('b', {'x': 2});
      await queue.flushNow();
      expect(await store.read('b'), {'x': 2});
    });
  });
}

class _SlowStore implements JsonStore {
  final List<String> log = [];

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 5));

  @override
  Future<Map<String, dynamic>?> read(String name) async => null;

  @override
  Future<void> write(String name, Map<String, dynamic> data) async {
    await _delay();
    log.add('write $name');
  }

  @override
  Future<void> delete(String name) async {
    await _delay();
    log.add('delete $name');
  }
}
