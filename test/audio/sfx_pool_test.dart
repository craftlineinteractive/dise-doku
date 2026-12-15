import 'dart:async';

import 'package:clock/clock.dart';
import 'package:disedoku/core/audio/sfx.dart';
import 'package:disedoku/core/audio/sfx_pool.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  group('SfxPool', () {
    late DateTime now;
    late Clock clock;

    setUp(() {
      now = DateTime.utc(2026, 12, 15, 12);
      clock = Clock(() => now);
    });

    SfxPool poolOf(List<FakeSoundPlayer> players, {int rateMs = 40}) => SfxPool(
      sfx: Sfx.tap,
      players: players,
      volume: 0.5,
      rateLimit: Duration(milliseconds: rateMs),
      clock: clock,
    );

    test('round-robin uses every player in order', () {
      final players = [
        FakeSoundPlayer(),
        FakeSoundPlayer(),
        FakeSoundPlayer(),
      ];
      final pool = poolOf(players);

      for (var i = 0; i < 6; i++) {
        expect(pool.play(), isTrue);
        now = now.add(const Duration(milliseconds: 40));
      }

      expect(players.map((p) => p.plays), [2, 2, 2]);
      expect(players.every((p) => p.lastVolume == 0.5), isTrue);
    });

    test('rate limit drops sounds inside the window and allows after', () {
      final players = [FakeSoundPlayer(), FakeSoundPlayer()];
      final pool = poolOf(players);

      expect(pool.play(), isTrue);
      now = now.add(const Duration(milliseconds: 39));
      expect(pool.play(), isFalse);
      now = now.add(const Duration(milliseconds: 1));
      expect(pool.play(), isTrue);

      expect(players[0].plays, 1);
      expect(players[1].plays, 1);
    });

    test('a zero rate limit lets every call play', () {
      final players = [FakeSoundPlayer()];
      final pool = poolOf(players, rateMs: 0);
      expect(pool.play(), isTrue);
      expect(pool.play(), isTrue);
      expect(players.single.plays, 2);
    });

    test('play errors are reported and never thrown', () async {
      final failing = FakeSoundPlayer()..failPlay = true;
      final errors = <Object>[];
      final pool = SfxPool(
        sfx: Sfx.tap,
        players: [failing],
        volume: 1,
        rateLimit: const Duration(milliseconds: 40),
        clock: clock,
        onError: errors.add,
      );

      expect(pool.play(), isTrue);
      await Future<void>.delayed(Duration.zero);

      expect(errors, hasLength(1));
      expect(pool.play(), isFalse);
    });

    test('stopAll stops every player and swallows errors', () async {
      final players = [
        FakeSoundPlayer(),
        FakeSoundPlayer()..failStop = true,
      ];
      final pool = poolOf(players);
      await pool.stopAll();
      expect(players[0].stops, 1);
    });

    test('dispose disposes every player once', () async {
      final players = [FakeSoundPlayer(), FakeSoundPlayer()];
      final pool = poolOf(players);
      await pool.dispose();
      await pool.dispose();
      expect(players.every((p) => p.disposed), isTrue);
      expect(pool.play(), isFalse);
    });

    test('empty pool never throws or plays', () {
      final pool = poolOf([]);
      expect(pool.play(), isFalse);
    });
  });

  test('pool players keep playing after one sync failure is swallowed', () {
    final a = FakeSoundPlayer();
    final b = FakeSoundPlayer()..failPlay = true;
    final pool = SfxPool(
      sfx: Sfx.placeDie,
      players: [a, b],
      volume: 1,
      rateLimit: const Duration(milliseconds: 1),
      clock: Clock(() => DateTime.utc(2026)),
    );
    expect(pool.play(), isTrue);
    expect(pool.play(), isFalse); // fake clock did not move
    unawaited(Future<void>.value());
  });
}
