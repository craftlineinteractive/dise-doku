import 'package:disedoku/core/audio/music_director.dart';
import 'package:disedoku/core/audio/music_track.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Route<dynamic> _route(String? name, {Map<String, Object?>? args}) =>
    MaterialPageRoute<void>(
      settings: RouteSettings(name: name, arguments: args),
      builder: (_) => const SizedBox.shrink(),
    );

void main() {
  group('trackForLocation', () {
    test('splash, home, shop, settings, credits and level complete use menu', () {
      for (final location in [
        '/splash',
        '/home',
        '/shop',
        '/settings',
        '/credits',
        '/levels',
        'levels',
        '/level-complete',
        '/level-complete/7',
        'levelComplete',
      ]) {
        expect(
          trackForLocation(location, 1),
          MusicTrack.menu,
          reason: location,
        );
      }
    });

    test('odd levels use gameA and even levels use gameB', () {
      expect(trackForLocation('/game/1', 1), MusicTrack.gameA);
      expect(trackForLocation('/game/2', 2), MusicTrack.gameB);
      expect(trackForLocation('/game/7', 7), MusicTrack.gameA);
      expect(trackForLocation('/game/8', 8), MusicTrack.gameB);
      expect(trackForLocation('/game/:level', 3), MusicTrack.gameA);
      expect(trackForLocation('/game/:level', 4), MusicTrack.gameB);
      expect(trackForLocation('/game', 5), MusicTrack.gameA);
      expect(trackForLocation('/game', 6), MusicTrack.gameB);
      expect(trackForLocation('/game/12?from=home', 12), MusicTrack.gameB);
    });

    test('a missing level falls back to the level argument', () {
      expect(trackForLocation('/game/:level', 10), MusicTrack.gameB);
      expect(trackForLocation('/game/:level', 11), MusicTrack.gameA);
      expect(trackForLocation('/game/:level', 0), MusicTrack.gameA);
    });

    test('dev pages and unknown routes keep the current music', () {
      for (final location in [
        '/dev/ui-gallery',
        '/dev/game-preview',
        '/dev/level-lab',
        '/dev/save-lab',
        '/dev/sound-lab',
        '/dev/map-lab',
        '/nope',
        '',
      ]) {
        expect(trackForLocation(location, 1), isNull, reason: location);
      }
    });
  });

  group('MusicNavigatorObserver', () {
    test('pushes the track for home, shop and game routes', () {
      final audio = FakeAudioService();
      final observer = MusicNavigatorObserver(audio: audio);

      observer.didPush(_route('home'), null);
      observer.didPush(_route('shop'), null);
      observer.didPush(_route('game', args: {'level': '3'}), null);
      observer.didPush(_route('game', args: {'level': '4'}), null);
      observer.didPush(_route('levelComplete', args: {'level': '4'}), null);

      expect(audio.screenMusic, [
        MusicTrack.menu,
        MusicTrack.menu,
        MusicTrack.gameA,
        MusicTrack.gameB,
        MusicTrack.menu,
      ]);
    });

    test('path-style route settings also map to tracks', () {
      final audio = FakeAudioService();
      final observer = MusicNavigatorObserver(audio: audio);

      observer.didPush(_route('/game/9'), null);
      observer.didPush(_route('/level-complete/9'), null);

      expect(audio.screenMusic, [MusicTrack.gameA, MusicTrack.menu]);
    });

    test('dev pages do not call setScreenMusic', () {
      final audio = FakeAudioService();
      final observer = MusicNavigatorObserver(audio: audio);

      observer.didPush(_route('/dev/ui-gallery'), null);
      observer.didPush(_route('/dev/sound-lab'), null);
      observer.didPush(_route('/dev/level-lab'), null);

      expect(audio.screenMusic, isEmpty);
    });

    test('popping a game back to home calls home once, not the popped game', () {
      final audio = FakeAudioService();
      final observer = MusicNavigatorObserver(audio: audio);

      observer.didPop(
        _route('game', args: {'level': '7'}),
        _route('home'),
      );

      expect(audio.screenMusic, [MusicTrack.menu]);
    });

    test('replacing a level with the next one uses the new level track', () {
      final audio = FakeAudioService();
      final observer = MusicNavigatorObserver(audio: audio);

      observer.didReplace(
        newRoute: _route('game', args: {'level': '8'}),
        oldRoute: _route('game', args: {'level': '7'}),
      );

      expect(audio.screenMusic, [MusicTrack.gameB]);
    });

    test('splash then home both ask for menu, and the controller keeps it', () {
      final audio = FakeAudioService();
      final observer = MusicNavigatorObserver(audio: audio);

      observer.didPush(_route('splash'), null);
      observer.didPush(_route('home'), null);

      expect(audio.screenMusic, [MusicTrack.menu, MusicTrack.menu]);
    });

    test('a missing route or level still maps safely', () {
      final audio = FakeAudioService();
      final observer = MusicNavigatorObserver(audio: audio);

      observer.didPush(_route(null), null);
      observer.didPush(_route('game'), null);

      expect(audio.screenMusic, [MusicTrack.gameA]);
    });
  });
}
