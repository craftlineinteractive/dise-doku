import 'package:clock/clock.dart';
import 'package:disedoku/core/audio/app_audio_service.dart';
import 'package:disedoku/core/audio/audio_config.dart';
import 'package:disedoku/core/audio/jingle.dart';
import 'package:disedoku/core/audio/music_track.dart';
import 'package:disedoku/core/audio/sfx.dart';
import 'package:disedoku/core/audio/sfx_choices.dart';
import 'package:disedoku/core/audio/sound_player.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  group('AppAudioService', () {
    test('preload configures context once and preloads every pool', () async {
      final factory = FakeSoundPlayerFactory();
      final warnings = <String>[];
      final service = AppAudioService(
        playerFactory: factory,
        onWarning: warnings.add,
      );
      addTearDown(service.dispose);

      await service.preload();
      await service.preload();

      expect(factory.configureCalls, 1);
      expect(factory.configuredRequestsFocus, AudioConfig.requestsAudioFocus);
      expect(service.isInitialized, isTrue);
      expect(service.degraded, isFalse);
      expect(service.preloadDuration, isNotNull);
      expect(warnings, isEmpty);

      final sfxPlayers = factory.ofKind(SoundPlayerKind.sfx);
      final expected = Sfx.values.fold<int>(
        0,
        (sum, sfx) => sum + AudioConfig.poolSizeFor(sfx),
      );
      expect(sfxPlayers, hasLength(expected));
      expect(
        sfxPlayers.where((p) => p.source == Sfx.tap.path),
        hasLength(AudioConfig.rapidPoolSize),
      );
      expect(
        sfxPlayers.where((p) => p.source == Sfx.placeDie.path),
        hasLength(AudioConfig.rapidPoolSize),
      );
      expect(
        sfxPlayers.where((p) => p.source == Sfx.undo.path),
        hasLength(AudioConfig.defaultPoolSize),
      );
      for (final sfx in Sfx.values) {
        expect(
          sfxPlayers.any((p) => p.source == chosenPathFor(sfx)),
          isTrue,
          reason: 'no player for ${sfx.name}',
        );
      }
      expect(factory.ofKind(SoundPlayerKind.jingle), hasLength(Jingle.values.length));
      expect(factory.ofKind(SoundPlayerKind.music), hasLength(2));
    });

    test('music set before preload starts after preload finishes', () async {
      final factory = FakeSoundPlayerFactory();
      final service = AppAudioService(playerFactory: factory);
      addTearDown(service.dispose);
      service.setScreenMusic(MusicTrack.menu);
      final music = factory.players.where((p) => p.kind == SoundPlayerKind.music);
      expect(music.every((p) => p.plays == 0), isTrue);

      await service.preload();
      await Future<void>.delayed(Duration.zero);

      final players = factory.ofKind(SoundPlayerKind.music);
      expect(players.any((p) => p.plays > 0 && p.source == MusicTrack.menu.path), isTrue);
    });

    test('a context failure degrades silently and keeps the game playable', () async {
      final factory = FakeSoundPlayerFactory()..failConfigure = true;
      final warnings = <String>[];
      final service = AppAudioService(
        playerFactory: factory,
        onWarning: warnings.add,
      );
      addTearDown(service.dispose);

      await service.preload();

      expect(service.degraded, isTrue);
      expect(service.degradedReason, contains('configure'));
      expect(warnings, hasLength(1));
      service.playSfx(Sfx.tap);
      await service.playJingle(Jingle.win);
      service.setScreenMusic(MusicTrack.menu);
      expect(factory.players, isEmpty);
    });

    test('one missing asset degrades and disposes partial players', () async {
      final factory = FakeSoundPlayerFactory()
        ..failSourcePaths.add(Sfx.undo.path);
      final warnings = <String>[];
      final service = AppAudioService(
        playerFactory: factory,
        onWarning: warnings.add,
      );
      addTearDown(service.dispose);

      await service.preload();

      expect(service.degraded, isTrue);
      expect(service.degradedReason, contains('missing asset'));
      expect(warnings, hasLength(1));
      expect(factory.players.every((p) => p.disposed), isTrue);
      service.playSfx(Sfx.tap);
      expect(factory.players.where((p) => p.plays > 0), isEmpty);
    });

    test('preload failure logs one warning only', () async {
      final factory = FakeSoundPlayerFactory()..failConfigure = true;
      final warnings = <String>[];
      final service = AppAudioService(
        playerFactory: factory,
        onWarning: warnings.add,
      );
      addTearDown(service.dispose);

      await service.preload();
      await service.preload();

      expect(warnings, hasLength(1));
    });

    test('sfx setting off silences playSfx and jingles, on restores', () async {
      final factory = FakeSoundPlayerFactory();
      final service = AppAudioService(playerFactory: factory);
      addTearDown(service.dispose);
      await service.preload();
      final taps = factory
          .ofKind(SoundPlayerKind.sfx)
          .where((p) => p.source == Sfx.tap.path)
          .toList();
      int tapPlays() => taps.fold(0, (sum, p) => sum + p.plays);

      service.playSfx(Sfx.tap);
      await Future<void>.delayed(Duration.zero);
      expect(tapPlays(), 1);

      service.setSettings(music: true, sfx: false);
      service.playSfx(Sfx.tap);
      await service.playJingle(Jingle.win);
      await Future<void>.delayed(Duration.zero);
      expect(tapPlays(), 1);
      expect(factory.ofKind(SoundPlayerKind.jingle).every((p) => p.plays == 0), isTrue);

      service.setSettings(music: true, sfx: true);
      // Rate limit uses the real clock; wait past 40 ms.
      await Future<void>.delayed(const Duration(milliseconds: 45));
      service.playSfx(Sfx.tap);
      await Future<void>.delayed(Duration.zero);
      expect(tapPlays(), 2);
    });

    test('sfx setting off stops a running jingle', () async {
      final factory = FakeSoundPlayerFactory();
      final service = AppAudioService(playerFactory: factory);
      addTearDown(service.dispose);
      await service.preload();
      final jingle = factory.ofKind(SoundPlayerKind.jingle).first;
      final future = service.playJingle(Jingle.win);
      await Future<void>.delayed(Duration.zero);
      expect(jingle.playing, isTrue);

      service.setSettings(music: true, sfx: false);
      await Future<void>.delayed(Duration.zero);
      expect(jingle.stops, greaterThanOrEqualTo(1));
      // Auto-complete is off, so let the safety timeout finish in fake time.
      await future.timeout(const Duration(seconds: 4), onTimeout: () {});
    });

    test('music setting off fades out and pauses; on fades the track back in', () {
      fakeAsync((async) {
        var now = DateTime.utc(2026, 12, 15, 12);
        final clock = Clock(() => now);
        final factory = FakeSoundPlayerFactory();
        final service = AppAudioService(playerFactory: factory, clock: clock);
        service.preload();
        async.flushMicrotasks();
        service.setScreenMusic(MusicTrack.menu);
        async.flushMicrotasks();
        final music = factory.ofKind(SoundPlayerKind.music);
        final active = music.firstWhere((p) => p.playing);
        now = now.add(AudioConfig.crossfade);
        async.elapse(AudioConfig.crossfade);
        expect(active.lastVolume, closeTo(AudioConfig.musicVolume, 0.001));

        service.setSettings(music: false, sfx: true);
        async.flushMicrotasks();
        now = now.add(AudioConfig.musicStopFade);
        async.elapse(AudioConfig.musicStopFade);
        expect(active.paused, isTrue);
        expect(active.lastVolume, closeTo(0, 0.001));

        service.setSettings(music: true, sfx: true);
        async.flushMicrotasks();
        now = now.add(AudioConfig.musicStopFade);
        async.elapse(AudioConfig.musicStopFade);
        expect(active.playing, isTrue);
        expect(active.lastVolume, closeTo(AudioConfig.musicVolume, 0.001));
        service.dispose();
        async.flushMicrotasks();
      });
    });

    test('a music change while music is off starts the current screen track on', () {
      fakeAsync((async) {
        var now = DateTime.utc(2026, 12, 15, 12);
        final factory = FakeSoundPlayerFactory();
        final service = AppAudioService(
          playerFactory: factory,
          clock: Clock(() => now),
          musicEnabled: false,
        );
        service.preload();
        async.flushMicrotasks();
        service.setScreenMusic(MusicTrack.gameB);
        async.flushMicrotasks();
        expect(factory.ofKind(SoundPlayerKind.music).every((p) => p.plays == 0), isTrue);

        service.setSettings(music: true, sfx: true);
        async.flushMicrotasks();
        now = now.add(AudioConfig.crossfade);
        async.elapse(AudioConfig.crossfade);
        final music = factory.ofKind(SoundPlayerKind.music);
        expect(
          music.any(
            (p) => p.playing && p.source == MusicTrack.gameB.path && p.lastVolume > 0.3,
          ),
          isTrue,
        );
        service.dispose();
        async.flushMicrotasks();
      });
    });

    test('jingle ducks music and restores when completion arrives', () {
      fakeAsync((async) {
        var now = DateTime.utc(2026, 12, 15, 12);
        final factory = FakeSoundPlayerFactory();
        final service = AppAudioService(
          playerFactory: factory,
          clock: Clock(() => now),
        );
        service.preload();
        async.flushMicrotasks();
        service.setScreenMusic(MusicTrack.menu);
        async.flushMicrotasks();
        now = now.add(AudioConfig.crossfade);
        async.elapse(AudioConfig.crossfade);
        final music = factory.ofKind(SoundPlayerKind.music).firstWhere((p) => p.playing);
        final jingle = factory.ofKind(SoundPlayerKind.jingle).first;

        final done = service.playJingle(Jingle.win);
        async.flushMicrotasks();
        now = now.add(AudioConfig.duckFade);
        async.elapse(AudioConfig.duckFade);
        expect(music.lastVolume, closeTo(AudioConfig.duckVolume, 0.001));
        expect(jingle.playing, isTrue);

        jingle.complete();
        async.flushMicrotasks();
        now = now.add(AudioConfig.duckFade);
        async.elapse(AudioConfig.duckFade);
        expect(music.lastVolume, closeTo(AudioConfig.musicVolume, 0.001));
        done.then((_) {});
        service.dispose();
        async.flushMicrotasks();
      });
    });

    test('jingle restores music after the safety timeout when completion never arrives', () {
      fakeAsync((async) {
        var now = DateTime.utc(2026, 12, 15, 12);
        final factory = FakeSoundPlayerFactory()
          ..jingleDuration = const Duration(milliseconds: 100);
        final service = AppAudioService(
          playerFactory: factory,
          clock: Clock(() => now),
        );
        service.preload();
        async.flushMicrotasks();
        service.setScreenMusic(MusicTrack.menu);
        async.flushMicrotasks();
        now = now.add(AudioConfig.crossfade);
        async.elapse(AudioConfig.crossfade);
        final music = factory.ofKind(SoundPlayerKind.music).firstWhere((p) => p.playing);

        service.playJingle(Jingle.lose);
        async.flushMicrotasks();
        now = now.add(AudioConfig.duckFade);
        async.elapse(AudioConfig.duckFade);
        expect(music.lastVolume, closeTo(AudioConfig.duckVolume, 0.001));

        // 100 ms jingle + 500 ms safety margin; completion never fires.
        now = now.add(const Duration(milliseconds: 650));
        async.elapse(const Duration(milliseconds: 650));
        async.flushMicrotasks();
        now = now.add(AudioConfig.duckFade);
        async.elapse(AudioConfig.duckFade);
        expect(music.lastVolume, closeTo(AudioConfig.musicVolume, 0.001));
        service.dispose();
        async.flushMicrotasks();
      });
    });

    test('a jingle with sfx off does nothing', () async {
      final factory = FakeSoundPlayerFactory();
      final service = AppAudioService(playerFactory: factory, sfxEnabled: false);
      addTearDown(service.dispose);
      await service.preload();
      service.playSfx(Sfx.tap);
      await service.playJingle(Jingle.win);
      await Future<void>.delayed(Duration.zero);
      expect(factory.players.where((p) => p.plays > 0), isEmpty);
    });

    test('suspend pauses music and stops sfx; resume restores', () async {
      final factory = FakeSoundPlayerFactory();
      final service = AppAudioService(playerFactory: factory);
      addTearDown(service.dispose);
      await service.preload();
      service.setScreenMusic(MusicTrack.menu);
      await Future<void>.delayed(Duration.zero);
      final music = factory.ofKind(SoundPlayerKind.music).firstWhere((p) => p.playing);
      final tap = factory.ofKind(SoundPlayerKind.sfx).firstWhere(
        (p) => p.source == Sfx.tap.path,
      );

      service.suspend();
      expect(service.isSuspended, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(music.paused, isTrue);
      expect(tap.stops, greaterThanOrEqualTo(1));

      service.playSfx(Sfx.tap);
      await service.playJingle(Jingle.win);
      await Future<void>.delayed(Duration.zero);
      expect(tap.plays, 0);

      service.resume();
      await Future<void>.delayed(Duration.zero);
      expect(service.isSuspended, isFalse);
      expect(music.resumes, 1);
    });

    test('runSuspended suspends around a fake ad and resumes after', () async {
      final factory = FakeSoundPlayerFactory();
      final service = AppAudioService(playerFactory: factory);
      addTearDown(service.dispose);
      await service.preload();
      service.setScreenMusic(MusicTrack.menu);
      await Future<void>.delayed(Duration.zero);
      final music = factory.ofKind(SoundPlayerKind.music).firstWhere((p) => p.playing);

      final result = await service.runSuspended(() async {
        expect(service.isSuspended, isTrue);
        final paused = music.paused;
        expect(paused, isTrue);
        return 7;
      });

      expect(result, 7);
      expect(service.isSuspended, isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(music.resumes, 1);
    });

    test('lifecycle pause silences everything and resumed restores music', () async {
      final factory = FakeSoundPlayerFactory();
      final service = AppAudioService(playerFactory: factory);
      addTearDown(service.dispose);
      await service.preload();
      service.setScreenMusic(MusicTrack.menu);
      await Future<void>.delayed(Duration.zero);
      final music = factory.ofKind(SoundPlayerKind.music).firstWhere((p) => p.playing);
      final tap = factory.ofKind(SoundPlayerKind.sfx).firstWhere(
        (p) => p.source == Sfx.tap.path,
      );

      service.handleLifecycle(AppLifecycleState.paused);
      await Future<void>.delayed(Duration.zero);
      service.playSfx(Sfx.tap);
      await service.playJingle(Jingle.win);
      await Future<void>.delayed(Duration.zero);
      expect(music.paused, isTrue);
      expect(tap.playing, isFalse);
      expect(tap.plays, 0);

      service.handleLifecycle(AppLifecycleState.resumed);
      await Future<void>.delayed(Duration.zero);
      expect(music.playing, isTrue);
    });

    test('lifecycle resumed does not resume music when music is disabled', () async {
      final factory = FakeSoundPlayerFactory();
      final service = AppAudioService(playerFactory: factory);
      addTearDown(service.dispose);
      await service.preload();
      service.setScreenMusic(MusicTrack.menu);
      await Future<void>.delayed(Duration.zero);
      final music = factory.ofKind(SoundPlayerKind.music).firstWhere((p) => p.playing);

      service.handleLifecycle(AppLifecycleState.inactive);
      await Future<void>.delayed(Duration.zero);
      service.setSettings(music: false, sfx: true);
      service.handleLifecycle(AppLifecycleState.resumed);
      await Future<void>.delayed(Duration.zero);
      expect(music.playing, isFalse);
    });

    test('a runtime player failure degrades without throwing', () async {
      final factory = FakeSoundPlayerFactory();
      final warnings = <String>[];
      final service = AppAudioService(
        playerFactory: factory,
        onWarning: warnings.add,
      );
      addTearDown(service.dispose);
      await service.preload();
      final tap = factory.ofKind(SoundPlayerKind.sfx).firstWhere(
        (p) => p.source == Sfx.tap.path,
      );
      tap.failPlay = true;

      service.playSfx(Sfx.tap);
      await Future<void>.delayed(Duration.zero);

      expect(service.degraded, isTrue);
      expect(warnings, hasLength(1));
      service.playSfx(Sfx.undo);
      await Future<void>.delayed(Duration.zero);
      expect(factory.ofKind(SoundPlayerKind.sfx).where((p) => p.plays > 0), isEmpty);
    });

    test('simulate degraded silences and restores audio', () async {
      final factory = FakeSoundPlayerFactory();
      final service = AppAudioService(playerFactory: factory);
      addTearDown(service.dispose);
      await service.preload();
      service.setScreenMusic(MusicTrack.menu);
      await Future<void>.delayed(Duration.zero);
      final music = factory.ofKind(SoundPlayerKind.music).firstWhere((p) => p.playing);

      service.simulateDegraded(true);
      expect(service.degraded, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(music.paused, isTrue);

      service.simulateDegraded(false);
      expect(service.degraded, isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(music.playing, isTrue);
    });

    test('dispose during a pending suspend stop does not throw', () async {
      final factory = FakeSoundPlayerFactory();
      final service = AppAudioService(playerFactory: factory);
      await service.preload();
      service.playSfx(Sfx.tap);
      service.suspend();
      service.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(factory.players.every((p) => p.disposed), isTrue);
      expect(service.degraded, isFalse);
    });

    test('dispose is safe twice and stops further sound', () async {
      final factory = FakeSoundPlayerFactory();
      final service = AppAudioService(playerFactory: factory);
      await service.preload();
      service.dispose();
      service.dispose();
      await Future<void>.delayed(Duration.zero);
      service.playSfx(Sfx.tap);
      service.setScreenMusic(MusicTrack.menu);
      expect(factory.players.every((p) => p.disposed), isTrue);
    });
  });
}
