import 'package:disedoku/core/audio/jingle.dart';
import 'package:disedoku/core/audio/sfx.dart';
import 'package:disedoku/core/feedback/app_game_events.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/ui_test_helpers.dart';
import 'fakes.dart';

AppGameEvents makeEvents({
  FakeAudioService? audio,
  FakeUiFeedback? haptics,
  bool sfxEnabled = true,
  bool hapticsEnabled = true,
  bool reduceMotion = false,
}) => AppGameEvents(
  audio: audio ?? FakeAudioService(),
  haptics: haptics ?? FakeUiFeedback(),
  sfxEnabled: sfxEnabled,
  hapticsEnabled: hapticsEnabled,
  reduceMotion: reduceMotion,
);

void main() {
  group('AppGameEvents mapping table', () {
    late FakeAudioService audio;
    late FakeUiFeedback haptics;
    late AppGameEvents events;

    setUp(() {
      audio = FakeAudioService();
      haptics = FakeUiFeedback();
      events = makeEvents(audio: audio, haptics: haptics);
    });

    tearDown(() => events.dispose());

    test('dieLifted plays pickupDie and selectionClick', () {
      events.dieLifted();
      expect(audio.sfx, [Sfx.pickupDie]);
      expect(haptics.selectionClicks, 1);
      expect(haptics.lightImpacts + haptics.mediumImpacts, 0);
    });

    test('dieDropped plays placeDie and lightImpact', () {
      events.dieDropped();
      expect(audio.sfx, [Sfx.placeDie]);
      expect(haptics.lightImpacts, 1);
    });

    test('dieReturnedToTray plays pickupDie and selectionClick', () {
      events.dieReturnedToTray();
      expect(audio.sfx, [Sfx.pickupDie]);
      expect(haptics.selectionClicks, 1);
    });

    test('placeRejected plays invalid and mediumImpact', () {
      events.placeRejected();
      expect(audio.sfx, [Sfx.invalid]);
      expect(haptics.mediumImpacts, 1);
    });

    test('clueMatched alone plays tileGreen and lightImpact', () async {
      events.clueMatched();
      expect(audio.sfx, [Sfx.tileGreen]);
      expect(haptics.lightImpacts, 1);
      await Future<void>.microtask(() {});
    });

    test('clueMatched after dieDropped in the same action keeps one haptic', () {
      events.dieDropped();
      events.clueMatched();
      expect(audio.sfx, [Sfx.placeDie, Sfx.tileGreen]);
      expect(haptics.lightImpacts, 1);
    });

    test('clueMatched on a later action gets its own haptic', () async {
      events.dieDropped();
      events.clueMatched();
      await Future<void>.microtask(() {});
      events.clueMatched();
      expect(haptics.lightImpacts, 2);
    });

    test('hintPlaced plays hint and mediumImpact', () {
      events.hintPlaced();
      expect(audio.sfx, [Sfx.hint]);
      expect(haptics.mediumImpacts, 1);
    });

    test('undoUsed plays undo and selectionClick', () {
      events.undoUsed();
      expect(audio.sfx, [Sfx.undo]);
      expect(haptics.selectionClicks, 1);
    });

    test('clearDecoysUsed plays whoosh and mediumImpact', () {
      events.clearDecoysUsed();
      expect(audio.sfx, [Sfx.whoosh]);
      expect(haptics.mediumImpacts, 1);
    });

    test('revealUsed plays hint and selectionClick', () {
      events.revealUsed();
      expect(audio.sfx, [Sfx.hint]);
      expect(haptics.selectionClicks, 1);
    });

    test('heartRefilled plays heartRefill and lightImpact', () {
      events.heartRefilled();
      expect(audio.sfx, [Sfx.heartRefill]);
      expect(haptics.lightImpacts, 1);
    });

    test('rewardClaimed with coins plays reward, coin and success', () {
      events.rewardClaimed(includesCoins: true);
      expect(audio.jingles, [Jingle.reward]);
      expect(audio.sfx, [Sfx.coin]);
      expect(haptics.successes, 1);
    });

    test('rewardClaimed without coins plays only the reward jingle', () {
      events.rewardClaimed(includesCoins: false);
      expect(audio.jingles, [Jingle.reward]);
      expect(audio.sfx, isEmpty);
      expect(haptics.successes, 1);
    });

    test('coinsEarned plays coin with no haptic', () {
      events.coinsEarned();
      expect(audio.sfx, [Sfx.coin]);
      expect(haptics.selectionClicks, 0);
    });

    test('restartOrHomeConfirm plays whoosh with no haptic', () {
      events.restartOrHomeConfirm();
      expect(audio.sfx, [Sfx.whoosh]);
      expect(haptics.selectionClicks + haptics.lightImpacts, 0);
    });
  });

  group('timed events', () {
    test('levelFinished plays the win jingle and the staggered finish hop', () {
      fakeAsync((async) {
        final audio = FakeAudioService();
        final haptics = FakeUiFeedback();
        final events = makeEvents(audio: audio, haptics: haptics);

        events.levelFinished(3);
        expect(audio.jingles, [Jingle.win]);
        expect(haptics.lightImpacts + haptics.heavyImpacts, 0);

        async.elapse(const Duration(milliseconds: 40));
        expect(haptics.lightImpacts, 1);
        async.elapse(const Duration(milliseconds: 30));
        expect(haptics.lightImpacts, 2);
        async.elapse(const Duration(milliseconds: 30));
        expect(haptics.heavyImpacts, 1);
        events.dispose();
      });
    });

    test('levelFinished skips every other die above 12', () {
      fakeAsync((async) {
        final haptics = FakeUiFeedback();
        final events = makeEvents(haptics: haptics);

        events.levelFinished(14); // ceil(14 / 2) = 7 ticks: 6 light + 1 heavy
        async.elapse(const Duration(seconds: 1));
        expect(haptics.lightImpacts, 6);
        expect(haptics.heavyImpacts, 1);
        events.dispose();
      });
    });

    test('reduce motion plays one heavy haptic and no stagger', () {
      fakeAsync((async) {
        final audio = FakeAudioService();
        final haptics = FakeUiFeedback();
        final events = makeEvents(
          audio: audio,
          haptics: haptics,
          reduceMotion: true,
        );

        events.levelFinished(14);
        expect(audio.jingles, [Jingle.win]);
        expect(haptics.heavyImpacts, 1);
        expect(haptics.lightImpacts, 0);
        async.elapse(const Duration(seconds: 1));
        expect(haptics.heavyImpacts, 1);
        events.dispose();
      });
    });

    test('levelFinished with zero dice still plays the jingle', () {
      fakeAsync((async) {
        final audio = FakeAudioService();
        final haptics = FakeUiFeedback();
        final events = makeEvents(audio: audio, haptics: haptics);
        events.levelFinished(0);
        expect(audio.jingles, [Jingle.win]);
        expect(haptics.lightImpacts + haptics.heavyImpacts, 0);
        events.dispose();
      });
    });

    test('levelLost plays the lose jingle, heavy haptic, heartLost 350 ms later', () {
      fakeAsync((async) {
        final audio = FakeAudioService();
        final haptics = FakeUiFeedback();
        final events = makeEvents(audio: audio, haptics: haptics);

        events.levelLost();
        expect(audio.jingles, [Jingle.lose]);
        expect(haptics.heavyImpacts, 1);
        expect(audio.sfx, isEmpty);

        async.elapse(const Duration(milliseconds: 349));
        expect(audio.sfx, isEmpty);
        async.elapse(const Duration(milliseconds: 1));
        expect(audio.sfx, [Sfx.heartLost]);
        events.dispose();
      });
    });

    test('levelLost timers are cancelled on dispose', () {
      fakeAsync((async) {
        final audio = FakeAudioService();
        final haptics = FakeUiFeedback();
        final events = makeEvents(audio: audio, haptics: haptics);
        events.levelLost();
        events.levelFinished(4);
        events.dispose();
        async.elapse(const Duration(seconds: 1));
        expect(audio.sfx, isEmpty);
        expect(haptics.lightImpacts, 0);
      });
    });
  });

  group('settings and reduce motion', () {
    test('sfx off silences every sound and keeps haptics', () {
      final audio = FakeAudioService();
      final haptics = FakeUiFeedback();
      final events = makeEvents(
        audio: audio,
        haptics: haptics,
        sfxEnabled: false,
      );
      addTearDown(events.dispose);

      events.dieLifted();
      events.dieDropped();
      events.clueMatched();
      events.placeRejected();
      events.hintPlaced();
      events.undoUsed();
      events.clearDecoysUsed();
      events.revealUsed();
      events.heartRefilled();
      events.rewardClaimed(includesCoins: true);
      events.coinsEarned();
      events.restartOrHomeConfirm();
      events.levelFinished(2);
      events.levelLost();

      expect(audio.sfx, isEmpty);
      expect(audio.jingles, isEmpty);
      expect(haptics.selectionClicks, 3);
      expect(haptics.lightImpacts, 2);
      expect(haptics.mediumImpacts, 3);
      expect(haptics.heavyImpacts, 1);
      expect(haptics.successes, 1);
    });

    test('haptics off silences every vibration and keeps sound', () {
      final audio = FakeAudioService();
      final haptics = FakeUiFeedback();
      final events = makeEvents(
        audio: audio,
        haptics: haptics,
        hapticsEnabled: false,
      );
      addTearDown(events.dispose);

      events.dieLifted();
      events.dieDropped();
      events.clueMatched();
      events.placeRejected();
      events.hintPlaced();
      events.undoUsed();
      events.clearDecoysUsed();
      events.revealUsed();
      events.heartRefilled();
      events.rewardClaimed(includesCoins: true);
      events.levelLost();

      expect(haptics.selectionClicks, 0);
      expect(haptics.lightImpacts, 0);
      expect(haptics.mediumImpacts, 0);
      expect(haptics.heavyImpacts, 0);
      expect(haptics.successes, 0);
      expect(audio.sfx, isNotEmpty);
      expect(audio.jingles, [Jingle.reward, Jingle.lose]);
    });

    test('both off is completely silent', () {
      final audio = FakeAudioService();
      final haptics = FakeUiFeedback();
      final events = makeEvents(
        audio: audio,
        haptics: haptics,
        sfxEnabled: false,
        hapticsEnabled: false,
      );
      addTearDown(events.dispose);
      events.dieLifted();
      events.dieDropped();
      events.levelLost();
      events.rewardClaimed(includesCoins: true);
      expect(audio.sfx, isEmpty);
      expect(audio.jingles, isEmpty);
      expect(haptics.selectionClicks, 0);
      expect(haptics.lightImpacts, 0);
      expect(haptics.mediumImpacts, 0);
      expect(haptics.heavyImpacts, 0);
      expect(haptics.successes, 0);
    });
  });
}
