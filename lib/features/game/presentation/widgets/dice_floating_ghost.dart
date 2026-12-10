import 'package:flutter/widgets.dart';

import 'dice_widget.dart';

/// The big lifted die that will follow a finger during drag-and-drop.
///
/// Visual only: no gesture handling, no hit testing. The drag layer positions
/// this widget itself.
class DiceFloatingGhost extends StatelessWidget {
  const DiceFloatingGhost({
    super.key,
    required this.value,
    required this.size,
    this.opacity = 0.95,
  });

  final int value;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: DiceWidget(value: value, size: size, dragging: true),
      ),
    );
  }
}
