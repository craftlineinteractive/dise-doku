import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// One flat colour, edge to edge: no gradient, no shapes, no painting.
///
/// Used by screens that must sit on a single tone (the game screen). Other
/// screens keep [GameBackground].
class FlatBackground extends StatelessWidget {
  const FlatBackground({super.key, this.color = AppColors.panelGrey});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: color);
  }
}
