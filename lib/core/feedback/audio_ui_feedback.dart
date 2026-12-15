import 'ui_feedback.dart';
import '../audio/audio_service.dart';
import '../audio/sfx.dart';

/// UI feedback that combines the audio service with the existing haptic
/// implementation. It composes a [UiFeedback] haptics delegate instead of
/// copying platform haptic calls.
class AudioUiFeedback implements UiFeedback {
  const AudioUiFeedback({required this.audio, required this.haptics});

  final AudioService audio;

  /// Existing haptic implementation (for example `HapticUiFeedback`).
  final UiFeedback haptics;

  @override
  void tap() {
    audio.playSfx(Sfx.tap);
    haptics.tap();
  }

  @override
  void success() {
    audio.playSfx(Sfx.rewardClaim);
    haptics.success();
  }

  @override
  void error() {
    audio.playSfx(Sfx.invalid);
    haptics.error();
  }

  @override
  void pop() {
    audio.playSfx(Sfx.tap);
    haptics.pop();
  }

  @override
  void toggle({bool? on}) {
    // Sound only when switched on; switching off stays silent.
    if (on != false) audio.playSfx(Sfx.toggle);
    haptics.toggle();
  }

  @override
  void dialogOpen() {
    audio.playSfx(Sfx.dialogOpen);
    haptics.dialogOpen();
  }

  @override
  void dialogClose() {
    audio.playSfx(Sfx.dialogClose);
    haptics.dialogClose();
  }

  @override
  void selectionClick() => haptics.selectionClick();

  @override
  void lightImpact() => haptics.lightImpact();

  @override
  void mediumImpact() => haptics.mediumImpact();

  @override
  void heavyImpact() => haptics.heavyImpact();
}
