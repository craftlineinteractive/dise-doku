import 'package:flutter/services.dart';

import 'ui_feedback.dart';

/// Real platform haptics, behind the existing [UiFeedback] seam.
///
/// Every impact checks [hapticsEnabled], so the Settings switch is respected
/// without touching a widget. Sound comes from `AudioUiFeedback`, which wraps
/// this class.
class HapticUiFeedback implements UiFeedback {
  const HapticUiFeedback({this.hapticsEnabled = true});

  final bool hapticsEnabled;

  @override
  void tap() => lightImpact();

  @override
  void success() => mediumImpact();

  @override
  void error() => heavyImpact();

  @override
  void pop() => selectionClick();

  @override
  void toggle({bool? on}) => selectionClick();

  @override
  void dialogOpen() {}

  @override
  void dialogClose() {}

  @override
  void selectionClick() {
    if (hapticsEnabled) HapticFeedback.selectionClick();
  }

  @override
  void lightImpact() {
    if (hapticsEnabled) HapticFeedback.lightImpact();
  }

  @override
  void mediumImpact() {
    if (hapticsEnabled) HapticFeedback.mediumImpact();
  }

  @override
  void heavyImpact() {
    if (hapticsEnabled) HapticFeedback.heavyImpact();
  }
}
