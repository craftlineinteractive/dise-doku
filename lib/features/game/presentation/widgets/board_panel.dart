import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_game_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';

/// The large rounded slab behind the board.
///
/// One flat fill, no border, no shadow. The board is centred inside it with
/// even padding, so a 3x3 and a 7x7 board sit the same way in the panel.
class BoardPanel extends StatelessWidget {
  const BoardPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: GameColors.boardPanel,
        borderRadius: AppRadii.panelAll,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: child,
      ),
    );
  }
}
