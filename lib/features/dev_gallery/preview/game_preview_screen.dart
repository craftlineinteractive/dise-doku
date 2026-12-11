import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared_widgets/indicators/heart_indicator.dart';
import '../../../shared_widgets/layout/game_scaffold.dart';
import '../../game/application/game_controller.dart';
import '../../game/application/game_state_mapper.dart';
import '../../game/data/sample_levels.dart';
import '../../game/domain/domain.dart';
import '../../game/presentation/widgets/board_view.dart';
import '../../game/presentation/widgets/booster_bar.dart';
import '../../game/presentation/widgets/dice_tray.dart';
import '../../game/presentation/widgets/game_hud.dart';
import 'preview_controls.dart';

/// Dev-only full game look, on the real rules engine and the sample levels.
class GamePreviewScreen extends ConsumerStatefulWidget {
  const GamePreviewScreen({super.key});

  @override
  ConsumerState<GamePreviewScreen> createState() => _GamePreviewScreenState();
}

class _GamePreviewScreenState extends ConsumerState<GamePreviewScreen> {
  int _boardIndex = 0;
  int _sizeIndex = 1;
  double _textScale = 1.0;

  GameController get _controller => ref.read(gameControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _controller.start(1);
  }

  void _loadBoard(int index) {
    setState(() => _boardIndex = index);
    _controller.start(index + 1);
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
                          child: const _PreviewGame(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              PreviewControls(
                boardNames: [
                  for (final level in SampleLevels.all) level.id,
                ],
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

class _PreviewGame extends ConsumerWidget {
  const _PreviewGame();

  static (int, int)? _cell(Position? position) =>
      position == null ? null : (position.row, position.col);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final game = session.game;

    if (game == null) return const SizedBox.shrink();
    final view = GameStateMapper.map(
      game,
      session.clues,
      hintCell: session.hintCell,
    );

    int? selectedIndex;
    final selected = session.selectedValue;
    if (selected != null) {
      final index = view.tray.slots.indexWhere(
        (slot) => slot.value == selected.value && slot.isDecoy == session.selectedIsDecoy,
      );
      if (index >= 0) selectedIndex = index;
    }

    return GameScaffold(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      topBar: GameHud(
        title: 'Level ${session.levelNumber}',
        moves: view.movesLeft,
        hearts: const HeartIndicator(count: 4, max: 5, size: 16),
        onHome: () {},
        onRestart: controller.restart,
      ),
      body: BoardView(
        board: view.board,
        onCellTap: controller.tapCell,
        landTrigger: session.landTrigger,
        placedCell: _cell(session.placedCell),
        invalidCell: _cell(session.invalidCell),
        shakeTrigger: session.shakeTrigger,
        revealTrigger: session.revealTrigger,
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DiceTray(
            tray: view.tray,
            slotSize: 36,
            selectedIndex: selectedIndex,
            onSlotSelected: (index) {
              final slot = view.tray.slots[index];
              if (slot.isUsedUp) return;
              controller.selectTray(
                DieValue(slot.value),
                isDecoy: slot.isDecoy,
              );
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          BoosterBar(
            hints: 3,
            undos: 3,
            clearDecoys: 2,
            reveals: 2,
            buttonSize: 48,
            onHint: controller.useHint,
            onUndo: controller.useUndo,
            onClearDecoys: controller.useClearDecoys,
            onReveal: controller.useReveal,
          ),
        ],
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
      'Tap a tray die, then an empty cell. Real rules, sample levels.',
      style: AppTextStyles.caption.copyWith(
        color: AppColors.navy.withValues(alpha: 0.7),
      ),
    );
  }
}
