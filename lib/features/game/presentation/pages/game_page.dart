import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_navigation.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_game_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/backgrounds/flat_background.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/confirm_dialog.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/indicators/game_loader.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/overlays/tutorial_overlay.dart';
import '../../../home/data/mock/player_mock.dart';
import '../../application/game_controller.dart';
import '../../application/game_state_mapper.dart';
import '../../domain/domain.dart';
import '../booster_names.dart';
import '../dialogs/booster_empty_dialog.dart';
import '../dialogs/lose_dialog.dart';
import '../dialogs/win_dialog.dart';
import '../widgets/board_panel.dart';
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

  @override
  void didUpdateWidget(covariant GamePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // "Next level" reuses this state with a new level number.
    if (oldWidget.level != widget.level) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.start(widget.level);
      });
    }
  }

  void _restart() => _controller.restart();

  void _confirmLeave() {
    ConfirmDialog.show(
      context,
      title: context.l10n.gameLeaveTitle,
      message: context.l10n.gameLeaveBody,
      confirmLabel: context.l10n.gameLeaveConfirm,
      confirmVariant: GameButtonVariant.danger,
      onConfirm: () {
        if (mounted) context.backOrHome();
      },
    );
  }

  void _confirmRestart() {
    ConfirmDialog.show(
      context,
      title: context.l10n.gameRestartTitle,
      message: context.l10n.gameRestartBody,
      confirmLabel: context.l10n.gameRestartConfirm,
      onConfirm: _restart,
    );
  }

  void _useBooster(BoosterKind kind) {
    final count = ref.read(playerMockProvider).boosterCount(kind);
    if (count <= 0) {
      showBoosterEmptyDialog(
        context,
        kind: kind,
        onWatchAd: () =>
            showGameToast(context, context.l10n.toastAdNotConnected),
        onBuy: () =>
            showGameToast(context, context.l10n.toastShopNotConnected),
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
    final l10n = context.l10n;
    final message =
        kind == BoosterKind.hint &&
            ref.read(gameControllerProvider).hintIsRemoval
        ? l10n.gameHintTakeBack
        : l10n.gameBoosterUsed(boosterName(l10n, kind));
    showGameToast(context, message, tone: GameToastTone.success);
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
      onDoubleCoins: () =>
          showGameToast(context, context.l10n.toastAdNotConnected),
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
      onWatchAd: () =>
          showGameToast(context, context.l10n.toastAdNotConnected),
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
    // The session may still hold the previous level for one frame.
    final game = session.levelNumber == widget.level ? session.game : null;

    ref.listen<GameSessionState>(gameControllerProvider, (previous, next) {
      if (previous?.rejectionTrigger != next.rejectionTrigger) {
        final message = rejectionText(context.l10n, next.rejection);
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
        background: const FlatBackground(color: GameColors.screenFlat),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        topBar: GameHud(
          title: context.l10n.commonLevelTitle(widget.level),
          moves: game?.movesLeft,
          hearts: player.hearts,
          maxHearts: player.maxHearts,
          onHome: _confirmLeave,
          onRestart: _confirmRestart,
        ),
        body: view == null
            ? const Center(
                child: GameLoader(size: 36, color: AppColors.navy),
              )
            : Padding(
                padding: const EdgeInsets.only(top: AppSpacing.lg),
                child: BoardPanel(
                  child: BoardView(
                    board: view.board,
                    onCellTap: controller.tapCell,
                    landTrigger: session.landTrigger,
                    placedCell: _cell(session.placedCell),
                    heldCell: _cell(session.heldCell),
                    invalidCell: _cell(session.invalidCell),
                    shakeTrigger: session.shakeTrigger,
                    revealTrigger: session.revealTrigger,
                  ),
                ),
              ),
        bottom: view == null
            ? const SizedBox.shrink()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  KeyedSubtree(
                    key: _trayKey,
                    child: DiceTray(
                      tray: view.tray,
                      slotSize: 48,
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
                  // Breathing room between the tray and the boosters.
                  const SizedBox(height: AppSpacing.lg),
                  KeyedSubtree(
                    key: _boosterKey,
                    child: BoosterBar(
                      hints: player.boosterCount(BoosterKind.hint),
                      undos: player.boosterCount(BoosterKind.undo),
                      clearDecoys: player.boosterCount(BoosterKind.clearDecoys),
                      reveals: player.boosterCount(BoosterKind.reveal),
                      buttonSize: 50,
                      allowEmptyTaps: true,
                      level: widget.level,
                      onLocked: (unlockLevel) => showGameToast(
                        context,
                        context.l10n.gameUnlocksAtLevel(unlockLevel),
                      ),
                      onHint: () => _useBooster(BoosterKind.hint),
                      onUndo: () => _useBooster(BoosterKind.undo),
                      onClearDecoys: () => _useBooster(BoosterKind.clearDecoys),
                      onReveal: () => _useBooster(BoosterKind.reveal),
                    ),
                  ),
                  // Breathing room between the booster row and the banner.
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
        floating: _tutorialActive
            ? Positioned.fill(
                child: TutorialOverlay(
                  steps: [
                    TutorialStep(
                      targetKey: _trayKey,
                      text: context.l10n.gameTutorialPlace,
                    ),
                    TutorialStep(
                      targetKey: _boosterKey,
                      text: context.l10n.gameTutorialBoosters,
                    ),
                  ],
                  onDone: () {
                    ref.read(playerMockProvider.notifier).markTutorialSeen();
                    setState(() => _tutorialActive = false);
                  },
                ),
              )
            : null,
      ),
    );
  }
}

