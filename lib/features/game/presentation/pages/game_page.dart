import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_navigation.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/confirm_dialog.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/indicators/heart_indicator.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/overlays/tutorial_overlay.dart';
import '../../../home/data/mock/player_mock.dart';
import '../../data/mock/demo_board_controller.dart';
import '../../data/mock/game_screen_mock.dart';
import '../dialogs/booster_empty_dialog.dart';
import '../dialogs/lose_dialog.dart';
import '../dialogs/win_dialog.dart';
import '../models/mock_boards.dart';
import '../widgets/board_view.dart';
import '../widgets/booster_bar.dart';
import '../widgets/dice_tray.dart';
import '../widgets/game_hud.dart';

/// Game shell: HUD, board, tray and boosters with mock interactions only.
class GamePage extends ConsumerStatefulWidget {
  const GamePage({super.key, required this.level});

  final int level;

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage> {
  late final DemoBoardController _demo = DemoBoardController(
    MockBoards.simple4x4(),
    MockBoards.tray(),
  );

  final GlobalKey _trayKey = GlobalKey(debugLabel: 'tutorial-tray');
  final GlobalKey _boosterKey = GlobalKey(debugLabel: 'tutorial-boosters');
  bool _tutorialActive = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(gameScreenMockProvider.notifier).start(widget.level);
      final player = ref.read(playerMockProvider);
      if (widget.level == 1 && !player.tutorialSeen) {
        setState(() => _tutorialActive = true);
      }
    });
  }

  @override
  void dispose() {
    _demo.dispose();
    super.dispose();
  }

  void _restart() {
    _demo.load(MockBoards.simple4x4(), MockBoards.tray());
    ref.read(gameScreenMockProvider.notifier).start(widget.level);
  }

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

    ref.read(playerMockProvider.notifier).useBooster(kind);
    if (kind == BoosterKind.clearDecoys) _demo.clearDecoys();
    if (kind == BoosterKind.reveal) _demo.revealHiddenClues();
    showGameToast(
      context,
      '${kind.label} used (mock)',
      tone: GameToastTone.success,
    );
  }

  Future<void> _handleWin(GameScreenState state) async {
    final notifier = ref.read(gameScreenMockProvider.notifier);
    notifier.setPhase(GamePhase.paused);

    await WinDialog.show(
      context,
      level: state.level,
      stars: state.stars,
      moves: state.moves,
      par: state.movesPar,
      coins: state.coinReward,
      onNext: () {
        ref
            .read(playerMockProvider.notifier)
          ..addCoins(state.coinReward)
          ..unlockNextLevel(state.level + 1);
        context.pushReplacement(AppRoutes.gameFor(state.level + 1));
      },
      onReplay: _restart,
      onHome: () => context.go(AppRoutes.homePath),
      onDoubleCoins: () =>
          showGameToast(context, 'Ad flow not connected yet'),
    );

    if (mounted) notifier.setPhase(GamePhase.playing);
  }

  Future<void> _handleLose(GameScreenState state) async {
    final notifier = ref.read(gameScreenMockProvider.notifier);
    notifier.setPhase(GamePhase.paused);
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

    if (mounted) notifier.setPhase(GamePhase.playing);
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(playerMockProvider);

    ref.listen<GameScreenState>(gameScreenMockProvider, (previous, next) {
      if (next.phase == GamePhase.won) _handleWin(next);
      if (next.phase == GamePhase.lost) _handleLose(next);
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: ListenableBuilder(
        listenable: _demo,
        builder: (context, _) => GameScaffold(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          topBar: GameHud(
            title: 'Level ${widget.level}',
            moves: _demo.moves,
            hearts: HeartIndicator(
              count: player.hearts,
              max: player.maxHearts,
              size: 16,
            ),
            onHome: _confirmLeave,
            onRestart: _confirmRestart,
          ),
          body: _BoardArea(demo: _demo),
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DiceTray(
                tray: _demo.tray,
                slotSize: 38,
                selectedIndex: _demo.selectedSlot,
                onSlotSelected: _demo.selectSlot,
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
                    onWin: ref.read(gameScreenMockProvider.notifier).forceWin,
                    onLose: ref.read(gameScreenMockProvider.notifier).forceLose,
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
      ),
    );
  }
}

class _BoardArea extends StatelessWidget {
  const _BoardArea({required this.demo});

  final DemoBoardController demo;

  @override
  Widget build(BuildContext context) {
    return BoardView(
      board: demo.board,
      onCellTap: demo.placeAt,
      landTrigger: demo.landTrigger,
      placedCell: demo.placedCell,
      invalidCell: demo.invalidCell,
      revealTrigger: demo.revealTrigger,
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
