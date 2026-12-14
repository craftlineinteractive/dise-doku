import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared_widgets/buttons/game_button.dart';
import '../../../shared_widgets/icons/app_icon.dart';
import '../../game/presentation/models/clue_visual.dart';
import '../../game/presentation/models/die_visual.dart';
import '../../game/presentation/models/mock_boards.dart';
import '../../game/presentation/widgets/board_view.dart';
import '../../game/presentation/widgets/booster_bar.dart';
import '../../game/presentation/widgets/clue_tile.dart';
import '../../game/presentation/widgets/dice_floating_ghost.dart';
import '../../game/presentation/widgets/dice_tray.dart';
import '../../game/presentation/widgets/dice_widget.dart';
import '../../game/presentation/widgets/game_hud.dart';
import '../../game/presentation/widgets/lifted_die.dart';
import '../gallery_section.dart';

/// Every dice face, kind, clue state and a live board, plus the link to the
/// full game preview route.
class GameVisualsSection extends StatefulWidget {
  const GameVisualsSection({super.key});

  @override
  State<GameVisualsSection> createState() => _GameVisualsSectionState();
}

class _GameVisualsSectionState extends State<GameVisualsSection> {
  static const List<ClueState> _states = ClueState.values;

  int _stateIndex = 0;
  int _selectedSlot = 0;
  int _revealTrigger = 0;

  /// Debug only: the lift this lab draws.
  double _lift = 0.5;

  ClueVisual get _clue {
    final state = _states[_stateIndex];
    return ClueVisual(
      side: ClueSide.top,
      lineIndex: 1,
      target: 8,
      current: state == ClueState.hidden ? 3 : 3,
      state: state,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: 'Game visuals',
      children: [
        const GalleryLabel('Dice faces · 32 / 44 / 56 px'),
        for (final size in const [32.0, 44.0, 56.0])
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var value = 1; value <= 6; value++)
                DiceWidget(value: value, size: size),
            ],
          ),
        const GalleryLabel('Kinds · normal, locked, decoy, ghost, dragging'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: const [
            DiceWidget(value: 5, size: 52),
            DiceWidget(value: 5, size: 52, kind: DieKind.locked),
            DiceWidget(value: 5, size: 52, kind: DieKind.decoy),
            DiceWidget(value: 5, size: 52, kind: DieKind.ghost),
            DiceWidget(value: 5, size: 52, dragging: true),
          ],
        ),
        const GalleryLabel('Clue tile · cycle states, reveal flips'),
        Center(
          child: AnimatedClueTile(
            clue: _clue,
            size: 74,
            revealTrigger: _revealTrigger,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            GameButton(
              label: 'Next state',
              size: GameButtonSize.small,
              onPressed: () => setState(() {
                _stateIndex = (_stateIndex + 1) % _states.length;
                _revealTrigger++;
              }),
            ),
            GameButton(
              label: 'Reveal flip',
              size: GameButtonSize.small,
              variant: GameButtonVariant.secondary,
              icon: AppIconType.eye,
              onPressed: () => setState(() {
                _stateIndex = 1;
                _revealTrigger++;
              }),
            ),
          ],
        ),
        const GalleryLabel('Die lift lab · slide the lift, 0 to 1'),
        SizedBox(
          width: 280,
          child: Slider(
            value: _lift,
            onChanged: (value) => setState(() => _lift = value),
          ),
        ),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final t in [0.0, 0.5, 1.0, _lift])
              SizedBox.square(
                dimension: 78,
                child: LiftedDie(value: 3, size: 60, fixedLift: t),
              ),
          ],
        ),
        const GalleryLabel('Tray · tap a slot to select'),
        DiceTray(
          tray: MockBoards.tray(),
          slotSize: 42,
          selectedIndex: _selectedSlot,
          onSlotSelected: (index) => setState(() => _selectedSlot = index),
        ),
        const GalleryLabel('HUD · moves, hearts, level'),
        GameHud(title: 'Level 7', moves: 24),
        const SizedBox(height: AppSpacing.md),
        const GalleryLabel('Booster bar'),
        const BoosterBar(hints: 3, undos: 0, clearDecoys: 2, reveals: 1),
        const GalleryLabel('Floating drag ghost'),
        const DiceFloatingGhost(value: 6, size: 46),
        const GalleryLabel('Staggered board — same widget as the preview'),
        SizedBox(
          height: 330,
          child: BoardView(
            board: MockBoards.staggered(),
            onCellTap: (row, col) {},
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GameButton(
          label: 'Open game preview',
          icon: AppIconType.play,
          expand: true,
          onPressed: () => context.push(AppRoutes.gamePreview),
        ),
        const GalleryLabel(
          'Preview has board picker, 3 device sizes and a text-scale slider.',
        ),
      ],
    );
  }
}
