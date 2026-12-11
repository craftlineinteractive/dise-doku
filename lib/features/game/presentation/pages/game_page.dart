import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_navigation.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/confirm_dialog.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/indicators/game_loader.dart';
import '../../../../shared_widgets/indicators/heart_indicator.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/overlays/tutorial_overlay.dart';
import '../../../home/data/mock/player_mock.dart';
import '../../application/game_controller.dart';
import '../../application/game_state_mapper.dart';
import '../../domain/domain.dart';
import '../dialogs/booster_empty_dialog.dart';
import '../dialogs/lose_dialog.dart';
import '../dialogs/win_dialog.dart';
import '../widgets/board_view.dart';
import '../widgets/booster_bar.dart';
import '../widgets/dice_tray.dart';
import '../widgets/game_hud.dart';

/// The real game screen: HUD, board, tray and boosters on the rules engine.
class GamePage extends ConsumerStatefulWidget {
  const GamePage({super.key, required this.level});

  final int level;

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage> {
  final GlobalKey _trayKey = GlobalKey(debugLabel: 'tutorial-tray');
  final GlobalKey _boosterKey = GlobalKey(debugLabel: 'tutorial-boosters');
  bool _tutorialActive = false;

  GameController get _controller => ref.read(gameControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Starting the level touches a provider, so it waits for the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.start(widget.level);
      if (widget.level == 1 && !ref.read(playerMockProvider).tutorialSeen) {
        setState(() => _tutorialActive = true);
      }
    });
  }

  void _restart() => _controller.restart();

  void _confirmLeave() {
    ConfirmDialog.show(
      context,
      title: 'Leave level?',
      message: 'Your progress in this level will be lost.',
      confirmLabel: 'Leave',
      confirmVariant: GameButtonVariant.danger,
      onConfirm: () {
        if (mounted) context.backOrHome();
      },
    );
  }

  void _confirmRestart() {
    ConfirmDialog.show(
      context,
      title: 'Restart level?',
      message: 'You will lose a heart. (Mock: no heart is spent.)',
      confirmLabel: 'Restart',
      onConfirm: _restart,
    );
  }

  void _useBooster(BoosterKind kind) {
    final count = ref.read(playerMockProvider).boosterCount(kind);
    if (count <= 0) {
      showBoosterEmptyDialog(
        context,
        kind: kind,
        onWatchAd: () => showGameToast(context, 'Ad flow not connected yet'),
        onBuy: () => showGameToast(context, 'Shop not connected yet'),
      );
      return;
    }

    final controller = _controller;
    final worked = switch (kind) {
      BoosterKind.hint => controller.useHint(),
      BoosterKind.undo => controller.useUndo(),
      BoosterKind.clearDecoys => controller.useClearDecoys(),
      BoosterKind.reveal => controller.useReveal(),
    };
    if (!worked) return;

    ref.read(playerMockProvider.notifier).useBooster(kind);
    showGameToast(
      context,
      '${kind.label} used',
      tone: GameToastTone.success,
    );
  }

  Future<void> _handleWin(GameSessionState session) async {
    final game = session.game!;
    final stars = LevelScore.stars(
      movesUsed: game.movesUsed,
      parMoves: game.level.parMoves,
    );
    final coins = LevelScore.coins(stars: stars);
    ref
        .read(playerMockProvider.notifier)
        .recordStars(session.levelNumber, stars);

    await WinDialog.show(
      context,
      level: session.levelNumber,
      stars: stars,
      moves: game.movesUsed,
      par: game.level.parMoves,
      coins: coins,
      onNext: () {
        ref
            .read(playerMockProvider.notifier)
          ..addCoins(coins)
          ..unlockNextLevel(session.levelNumber + 1);
        context.pushReplacement(AppRoutes.gameFor(session.levelNumber + 1));
      },
      onReplay: _restart,
      onHome: () => context.go(AppRoutes.homePath),
      onDoubleCoins: () => showGameToast(context, 'Ad flow not connected yet'),
    );
  }

  Future<void> _handleLose(GameSessionState session) async {
    final player = ref.read(playerMockProvider);
    await LoseDialog.show(
      context,
      hearts: player.hearts,
      maxHearts: player.maxHearts,
      onRetry: () {
        ref.read(playerMockProvider.notifier).loseHeart();
        _restart();
      },
      onWatchAd: () => showGameToast(context, 'Ad flow not connected yet'),
      onHome: () => context.go(AppRoutes.homePath),
    );
  }

  static (int, int)? _cell(Position? position) =>
      position == null ? null : (position.row, position.col);

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(playerMockProvider);
    final session = ref.watch(gameControllerProvider);
    final controller = _controller;
    final game = session.game;

    ref.listen<GameSessionState>(gameControllerProvider, (previous, next) {
      if (previous?.rejectionTrigger != next.rejectionTrigger) {
        final message = next.rejection?.message;
        if (message != null && mounted) showGameToast(context, message);
      }
      // Only react to this route's level; the previous win may still be in
      // the provider for one frame after a "Next level" replacement.
      if (next.levelNumber != widget.level) return;
      final before = previous?.game?.status;
      final now = next.game?.status;
      if (now == GameStatus.won && before != GameStatus.won) _handleWin(next);
      if (now == GameStatus.lost && before != GameStatus.lost) _handleLose(next);
    });

    final view = game == null
        ? null
        : GameStateMapper.map(
            game,
            session.clues,
            hintCell: session.hintCell,
          );

    int? selectedIndex;
    final selected = session.selectedValue;
    if (view != null && selected != null) {
      final index = view.tray.slots.indexWhere(
        (slot) => slot.value == selected.value && slot.isDecoy == session.selectedIsDecoy,
      );
      if (index >= 0) selectedIndex = index;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: GameScaffold(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        topBar: GameHud(
          title: 'Level ${widget.level}',
          moves: game?.movesLeft ?? 0,
          hearts: HeartIndicator(
            count: player.hearts,
            max: player.maxHearts,
            size: 16,
          ),
          onHome: _confirmLeave,
          onRestart: _confirmRestart,
        ),
        body: view == null
            ? const Center(
                child: GameLoader(size: 36, color: AppColors.navy),
              )
            : BoardView(
                board: view.board,
                onCellTap: controller.tapCell,
                landTrigger: session.landTrigger,
                placedCell: _cell(session.placedCell),
                invalidCell: _cell(session.invalidCell),
                shakeTrigger: session.shakeTrigger,
                revealTrigger: session.revealTrigger,
              ),
        bottom: view == null
            ? const SizedBox.shrink()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KeyedSubtree(
                    key: _trayKey,
                    child: DiceTray(
                      tray: view.tray,
                      slotSize: 38,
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
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  KeyedSubtree(
                    key: _boosterKey,
                    child: BoosterBar(
                      hints: player.boosterCount(BoosterKind.hint),
                      undos: player.boosterCount(BoosterKind.undo),
                      clearDecoys: player.boosterCount(BoosterKind.clearDecoys),
                      reveals: player.boosterCount(BoosterKind.reveal),
                      buttonSize: 50,
                      allowEmptyTaps: true,
                      onHint: () => _useBooster(BoosterKind.hint),
                      onUndo: () => _useBooster(BoosterKind.undo),
                      onClearDecoys: () => _useBooster(BoosterKind.clearDecoys),
                      onReveal: () => _useBooster(BoosterKind.reveal),
                    ),
                  ),
                ],
              ),
        floating: Stack(
          children: [
            if (kDebugMode)
              Positioned(
                right: 4,
                top: 96,
                child: _DebugButtons(
                  onWin: controller.debugSolve,
                  onLose: controller.debugExpendMoves,
                ),
              ),
            if (_tutorialActive)
              Positioned.fill(
                child: TutorialOverlay(
                  steps: [
                    TutorialStep(
                      targetKey: _trayKey,
                      text: 'Tap a die, then an empty cell to place it.',
                    ),
                    TutorialStep(
                      targetKey: _boosterKey,
                      text: 'Stuck? Boosters help you out of a corner.',
                    ),
                  ],
                  onDone: () {
                    ref.read(playerMockProvider.notifier).markTutorialSeen();
                    setState(() => _tutorialActive = false);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DebugButtons extends StatelessWidget {
  const _DebugButtons({required this.onWin, required this.onLose});

  final VoidCallback onWin;
  final VoidCallback onLose;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 104,
          child: GameButton(
            label: 'Force win',
            size: GameButtonSize.small,
            variant: GameButtonVariant.secondary,
            expand: true,
            onPressed: onWin,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          width: 104,
          child: GameButton(
            label: 'Force lose',
            size: GameButtonSize.small,
            variant: GameButtonVariant.danger,
            expand: true,
            onPressed: onLose,
          ),
        ),
      ],
    );
  }
}
