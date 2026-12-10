import 'package:flutter/widgets.dart';

import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';

/// One implementation of the game press: the control shrinks to 95% and
/// darkens, then bounces back with an overshoot. No lip, no sink, no outline.
///
/// Mix into a `State` that also uses `SingleTickerProviderStateMixin`:
/// ```dart
/// class _State extends State<X>
///     with SingleTickerProviderStateMixin, PressableScale<X> {}
/// ```
mixin PressableScale<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController _pressController;

  /// Listenable driving every pressed-state rebuild.
  Animation<double> get pressAnimation => _pressController;

  /// 0 = fully released, 1 = fully pressed.
  double get pressProgress => _pressController.value;

  /// Shrink while pressed. 0.95 at full press.
  double get pressScale => 1 - 0.05 * pressProgress;

  void initPressable() {
    _pressController = AnimationController(
      vsync: this,
      duration: AppDurations.fast,
    );
  }

  void pressDown() {
    _pressController.animateTo(
      1,
      duration: AppDurations.instant,
      curve: AppCurves.pressDown,
    );
  }

  void pressUp() {
    _pressController.animateBack(
      0,
      duration: AppDurations.base,
      curve: AppCurves.bounce,
    );
  }

  void pressCancel() {
    _pressController.animateBack(
      0,
      duration: AppDurations.fast,
      curve: AppCurves.smooth,
    );
  }

  void disposePressable() {
    _pressController.dispose();
  }
}
