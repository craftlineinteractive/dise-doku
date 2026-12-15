import 'package:disedoku/core/audio/sfx.dart';
import 'package:disedoku/core/feedback/audio_ui_feedback.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/ui_test_helpers.dart';
import 'fakes.dart';

void main() {
  late FakeAudioService audio;
  late FakeUiFeedback haptics;
  late AudioUiFeedback feedback;

  setUp(() {
    audio = FakeAudioService();
    haptics = FakeUiFeedback();
    feedback = AudioUiFeedback(audio: audio, haptics: haptics);
  });

  test('tap plays tap sfx and asks the haptics delegate for tap', () {
    feedback.tap();
    expect(audio.sfx, [Sfx.tap]);
    expect(haptics.taps, 1);
  });

  test('toggle on plays toggle sfx and a toggle haptic', () {
    feedback.toggle(on: true);
    expect(audio.sfx, [Sfx.toggle]);
    expect(haptics.toggles, 1);
  });

  test('toggle off is silent but keeps the selection haptic', () {
    feedback.toggle(on: false);
    expect(audio.sfx, isEmpty);
    expect(haptics.toggles, 1);
  });

  test('toggle without a value (tab change) plays the toggle sound', () {
    feedback.toggle();
    expect(audio.sfx, [Sfx.toggle]);
    expect(haptics.toggles, 1);
  });

  test('dialog open and close play their sfx and never vibrate', () {
    feedback.dialogOpen();
    feedback.dialogClose();
    expect(audio.sfx, [Sfx.dialogOpen, Sfx.dialogClose]);
    expect(haptics.dialogsOpened, 1);
    expect(haptics.dialogsClosed, 1);
    expect(
      haptics.selectionClicks +
          haptics.lightImpacts +
          haptics.mediumImpacts +
          haptics.heavyImpacts,
      0,
    );
  });

  test('success plays rewardClaim and delegates the success haptic', () {
    feedback.success();
    expect(audio.sfx, [Sfx.rewardClaim]);
    expect(haptics.successes, 1);
  });

  test('error plays invalid and delegates the error haptic', () {
    feedback.error();
    expect(audio.sfx, [Sfx.invalid]);
    expect(haptics.errors, 1);
  });

  test('pop plays tap sfx and delegates pop', () {
    feedback.pop();
    expect(audio.sfx, [Sfx.tap]);
    expect(haptics.pops, 1);
  });

  test('impact methods are haptic only, with no extra sound', () {
    feedback.selectionClick();
    feedback.lightImpact();
    feedback.mediumImpact();
    feedback.heavyImpact();
    expect(audio.sfx, isEmpty);
    expect(haptics.selectionClicks, 1);
    expect(haptics.lightImpacts, 1);
    expect(haptics.mediumImpacts, 1);
    expect(haptics.heavyImpacts, 1);
  });
}
