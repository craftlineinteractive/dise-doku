import 'package:clock/clock.dart';
import 'package:disedoku/core/audio/audio_config.dart';
import 'package:disedoku/core/audio/music_controller.dart';
import 'package:disedoku/core/audio/music_track.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeSoundPlayerFactory factory;
  late FakeSoundPlayer a;
  late FakeSoundPlayer b;
  late MusicController controller;
  late DateTime now;

  void make(FakeAsync async) {
    factory = FakeSoundPlayerFactory();
    now = DateTime.utc(2026, 12, 15, 12);
    controller = MusicController(
      factory: factory,
      musicVolume: AudioConfig.musicVolume,
      duckVolume: AudioConfig.duckVolume,
      crossfade: AudioConfig.crossfade,
      duckFade: AudioConfig.duckFade,
      stopFade: AudioConfig.musicStopFade,
      clock: Clock(() => now),
    );
    a = factory.players[0];
    b = factory.players[1];
  }

  void advance(FakeAsync async, Duration duration) {
    now = now.add(duration);
    async.elapse(duration);
  }

  test('starts a track on one looping player at the configured volume', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      expect(b.source, MusicTrack.menu.path);
      expect(b.loop, isTrue);
      expect(b.plays, 1);
      expect(b.lastVolume, closeTo(AudioConfig.musicVolume, 0.0001));
      expect(controller.currentTrack, MusicTrack.menu);
      expect(a.playing, isFalse);
      expect(a.stops, greaterThanOrEqualTo(1));
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('same track does not restart or reload', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);
      final plays = b.plays;
      final sources = b.sources.length;

      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      expect(b.plays, plays);
      expect(b.sources.length, sources);
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('cross-fade goes from the old track to the new one in 600 ms', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      controller.setTrack(MusicTrack.gameA);
      async.flushMicrotasks();
      advance(async, const Duration(milliseconds: 300));

      // Halfway: the incoming track has risen and the old one is falling.
      expect(a.source, MusicTrack.gameA.path);
      expect(b.lastVolume, greaterThan(0.1));
      expect(b.lastVolume, lessThan(AudioConfig.musicVolume));
      expect(controller.activeVolume, closeTo(a.lastVolume, 0.02));

      advance(async, const Duration(milliseconds: 320));

      expect(a.lastVolume, closeTo(AudioConfig.musicVolume, 0.0001));
      expect(b.lastVolume, closeTo(0, 0.0001));
      expect(b.playing, isFalse);
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('odd and even levels can alternate the two game tracks', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);
      controller.setTrack(MusicTrack.gameA);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);
      expect(a.playing, isTrue);

      controller.setTrack(MusicTrack.gameB);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);
      expect(b.playing, isTrue);
      expect(a.playing, isFalse);
      expect(controller.currentTrack, MusicTrack.gameB);
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('null fades out and stops the music after the stop fade', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      controller.setTrack(null);
      async.flushMicrotasks();
      advance(async, const Duration(milliseconds: 200));
      expect(b.lastVolume, greaterThan(0));
      expect(b.lastVolume, lessThan(AudioConfig.musicVolume));

      advance(async, const Duration(milliseconds: 220));
      expect(b.lastVolume, closeTo(0, 0.0001));
      expect(b.playing, isFalse);
      expect(controller.targetTrack, isNull);
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('duck lowers to duck volume and unduck restores in 250 ms', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      controller.duck();
      advance(async, AudioConfig.duckFade);
      expect(b.lastVolume, closeTo(AudioConfig.duckVolume, 0.0001));

      controller.unduck();
      advance(async, AudioConfig.duckFade);
      expect(b.lastVolume, closeTo(AudioConfig.musicVolume, 0.0001));
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('a new track while ducked fades in at duck volume', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      controller.duck();
      advance(async, AudioConfig.duckFade);
      controller.setTrack(MusicTrack.gameB);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      expect(a.lastVolume, closeTo(AudioConfig.duckVolume, 0.0001));
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('pause and resume keep the same track and fade back in', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      controller.pause();
      async.flushMicrotasks();
      expect(b.paused, isTrue);
      expect(controller.isPaused, isTrue);

      controller.resume();
      async.flushMicrotasks();
      advance(async, AudioConfig.musicStopFade);
      expect(b.resumes, 1);
      expect(b.playing, isTrue);
      expect(b.lastVolume, closeTo(AudioConfig.musicVolume, 0.0001));
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('pause with fade fades to zero before pausing', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      controller.pause(fade: true);
      async.flushMicrotasks();
      advance(async, const Duration(milliseconds: 200));
      expect(b.playing, isTrue);
      expect(b.lastVolume, lessThan(AudioConfig.musicVolume));

      advance(async, const Duration(milliseconds: 220));
      expect(b.lastVolume, closeTo(0, 0.0001));
      expect(b.paused, isTrue);
      expect(b.playing, isFalse);

      controller.resume();
      async.flushMicrotasks();
      advance(async, AudioConfig.musicStopFade);
      expect(b.playing, isTrue);
      expect(b.lastVolume, closeTo(AudioConfig.musicVolume, 0.0001));
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('resume after pause during a cross-fade plays the target track', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      controller.setTrack(MusicTrack.gameA);
      async.flushMicrotasks();
      controller.pause();
      async.flushMicrotasks();
      controller.resume();
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      expect(controller.currentTrack, MusicTrack.gameA);
      expect(a.playing, isTrue);
      expect(a.lastVolume, closeTo(AudioConfig.musicVolume, 0.0001));
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('player errors are passed to onError and never throw', () {
    fakeAsync((async) {
      factory = FakeSoundPlayerFactory();
      final errors = <Object>[];
      controller = MusicController(
        factory: factory,
        musicVolume: AudioConfig.musicVolume,
        duckVolume: AudioConfig.duckVolume,
        crossfade: AudioConfig.crossfade,
        duckFade: AudioConfig.duckFade,
        stopFade: AudioConfig.musicStopFade,
        clock: Clock(() => now),
        onError: errors.add,
      );
      factory.players[1].failSetSource = true;
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      expect(errors, isNotEmpty);
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('jumpNearEnd seeks the active track to duration minus beforeEnd', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      advance(async, AudioConfig.crossfade);

      b.duration = const Duration(seconds: 10);
      controller.jumpNearEnd(const Duration(seconds: 2));
      async.flushMicrotasks();
      expect(b.seeks, 1);
      expect(b.lastSeek, const Duration(seconds: 8));

      // A player with no duration reports no seek, and never throws.
      b.duration = null;
      controller.jumpNearEnd(const Duration(seconds: 2));
      async.flushMicrotasks();
      expect(b.seeks, 1);
      controller.dispose();
      async.flushMicrotasks();
    });
  });

  test('dispose stops fades and disposes both players', () {
    fakeAsync((async) {
      make(async);
      controller.setTrack(MusicTrack.menu);
      async.flushMicrotasks();
      controller.dispose();
      async.flushMicrotasks();
      expect(a.disposed, isTrue);
      expect(b.disposed, isTrue);
    });
  });
}
