import 'package:flutter/widgets.dart';

import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_shadows.dart';

/// One implementation of the "chunky game button" press animation.
///
/// Mix into a `State` that also uses `SingleTickerProviderStateMixin`:
/// ```dart
/// class _State extends State<X>
///     with SingleTickerProviderStateMixin, PressableScale<X>, PressableSink<X> {}
/// ```
mixin PressableScale<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController _pressController;

  /// Listenable driving every pressed-state rebuild.
  Animation<double> get pressAnimation => _pressController;

  /// 0 = fully released, 1 = fully pressed.
  double get pressProgress => _pressController.value;

  /// Slight shrink while pressed.
  double get pressScale => 1 - 0.03 * pressProgress;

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
      curve: AppCurves.pop,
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

/// Adds the "face sinks onto its lip" metric to [PressableScale].
mixin PressableSink<T extends StatefulWidget> on State<T>, PressableScale<T> {
  /// How far the face slides down while pressed.
  double get sinkOffset => AppShadows.pressDepth * pressProgress;
}
