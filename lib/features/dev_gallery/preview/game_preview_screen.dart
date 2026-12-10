import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared_widgets/indicators/heart_indicator.dart';
import '../../../shared_widgets/layout/game_scaffold.dart';
import '../../game/data/mock/demo_board_controller.dart';
import '../../game/presentation/models/board_visual.dart';
import '../../game/presentation/models/mock_boards.dart';
import '../../game/presentation/widgets/board_view.dart';
import '../../game/presentation/widgets/booster_bar.dart';
import '../../game/presentation/widgets/dice_tray.dart';
import '../../game/presentation/widgets/game_hud.dart';
import 'preview_controls.dart';

/// Dev-only full game look: HUD, board, tray, boosters and the demo logic
/// that places a die when you tap an empty cell.
class GamePreviewScreen extends StatefulWidget {
  const GamePreviewScreen({super.key});

  @override
  State<GamePreviewScreen> createState() => _GamePreviewScreenState();
}

class _GamePreviewScreenState extends State<GamePreviewScreen> {
  late final List<BoardVisual> _boards = MockBoards.all;
  late final DemoBoardController _demo = DemoBoardController(
    _boards.first,
    MockBoards.tray(),
  );

  int _boardIndex = 0;
  int _sizeIndex = 1;
  double _textScale = 1.0;

  @override
  void dispose() {
    _demo.dispose();
    super.dispose();
  }

  void _loadBoard(int index) {
    setState(() => _boardIndex = index);
    _demo.load(_boards[index], MockBoards.tray());
  }

  @override
  Widget build(BuildContext context) {
    final size = PreviewControls.sizes[_sizeIndex];

    return ColoredBox(
      color: AppColors.skyMid,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: size.width,
                      height: size.height,
                      child: ClipRRect(
                        borderRadius: AppRadii.dialogAll,
                        child: MediaQuery(
                          data: MediaQuery.of(
                            context,
                          ).copyWith(textScaler: TextScaler.linear(_textScale)),
                          child: _DemoGame(demo: _demo),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              PreviewControls(
                boardNames: MockBoards.names,
                selectedBoard: _boardIndex,
                onBoardSelected: _loadBoard,
                deviceSizes: PreviewControls.sizes,
                selectedSize: _sizeIndex,
                onSizeSelected: (index) => setState(() => _sizeIndex = index),
                textScale: _textScale,
                onTextScaleChanged: (value) =>
                    setState(() => _textScale = value),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoGame extends StatelessWidget {
  const _DemoGame({required this.demo});

  final DemoBoardController demo;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: demo,
      builder: (context, _) => GameScaffold(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        topBar: GameHud(
          title: 'Level 7',
          moves: demo.moves,
          hearts: const HeartIndicator(count: 4, max: 5, size: 16),
          onHome: () {},
          onRestart: () => demo.load(MockBoards.simple4x4(), MockBoards.tray()),
        ),
        body: BoardView(
          board: demo.board,
          onCellTap: demo.placeAt,
          landTrigger: demo.landTrigger,
          placedCell: demo.placedCell,
          invalidCell: demo.invalidCell,
          revealTrigger: demo.revealTrigger,
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DiceTray(
              tray: demo.tray,
              slotSize: 36,
              selectedIndex: demo.selectedSlot,
              onSlotSelected: demo.selectSlot,
            ),
            const SizedBox(height: AppSpacing.xs),
            BoosterBar(
              hints: 3,
              undos: 0,
              clearDecoys: 2,
              reveals: 1,
              buttonSize: 48,
              onClearDecoys: demo.clearDecoys,
              onReveal: demo.revealHiddenClues,
            ),
          ],
        ),
      ),
    );
  }
}

/// Small hint strip under the preview title, used by the gallery link.
class PreviewCaption extends StatelessWidget {
  const PreviewCaption({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Tap a tray die, then an empty cell. No rules, demo only.',
      style: AppTextStyles.caption.copyWith(
        color: AppColors.navy.withValues(alpha: 0.7),
      ),
    );
  }
}
