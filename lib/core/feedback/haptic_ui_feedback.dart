import 'package:flutter/services.dart';

import 'ui_feedback.dart';

/// Real platform haptics, behind the existing [UiFeedback] seam.
///
/// Every impact checks [hapticsEnabled], so the Settings switch is respected
/// without touching a widget. Sound hooks stay silent until the audio service
/// ships.
class HapticUiFeedback implements UiFeedback {
  const HapticUiFeedback({this.hapticsEnabled = true});

  final bool hapticsEnabled;

  @override
  void tap() {}

  @override
  void success() {}

  @override
  void error() {}

  @override
  void pop() {}

  @override
  void toggle() {}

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
