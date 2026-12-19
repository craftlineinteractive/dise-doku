import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ads/ads_providers.dart';
import '../../../../core/ads/rewarded_ad_service.dart';
import '../../../../core/config/game_economy_config.dart';
import '../../../../core/feedback/app_game_events.dart';
import '../../../../core/routing/app_navigation.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/back_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_game_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/backgrounds/flat_background.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/confirm_dialog.dart';
import '../../../../shared_widgets/dialogs/no_hearts_dialog.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/indicators/game_loader.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/lottie/lottie_cache.dart';
import '../../../../shared_widgets/lottie/lottie_role.dart';
import '../../../../shared_widgets/overlays/tutorial_overlay.dart';
import '../../../hearts/application/hearts_controller.dart';
import '../../../hearts/domain/heart_rules.dart';
import '../../../levels/domain/section_features.dart';
import '../../../profile/application/economy_service.dart';
import '../../../profile/application/profile_controller.dart';
import '../../../profile/domain/booster_kind.dart';
import '../../../settings/application/settings_controller.dart';
import '../../application/game_controller.dart';
import '../../application/game_state_mapper.dart';
import '../../data/in_progress_store.dart';
import '../../domain/domain.dart';
import '../booster_names.dart';
import '../dialogs/booster_empty_dialog.dart';
import '../dialogs/hint_ad_dialog.dart';
import '../dialogs/lose_dialog.dart';
import '../feature_labels.dart';
import '../models/die_drag.dart';
import '../models/die_visual.dart';
import '../painters/board_metrics.dart';
import '../widgets/board_geometry.dart';
import '../widgets/board_panel.dart';
import '../widgets/board_view.dart';
import '../widgets/booster_bar.dart';
import '../widgets/clear_decoys_tutorial.dart';
import '../widgets/dice_tray.dart';
import '../widgets/game_hud.dart';
import '../widgets/lifted_die.dart';
import '../widgets/new_feature_chip.dart';

/// The real game screen: HUD, board, tray and boosters on the rules engine.
class GamePage extends ConsumerStatefulWidget {
  const GamePage({super.key, required this.level});

  final int level;

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage>
    with WidgetsBindingObserver {
  final GlobalKey _trayKey = GlobalKey(debugLabel: 'tutorial-tray');
  final GlobalKey _boosterKey = GlobalKey(debugLabel: 'tutorial-boosters');
  final GlobalKey _clearDecoysKey = GlobalKey(debugLabel: 'tutorial-clear');
  bool _tutorialActive = false;
  bool _clearTutorialActive = false;

  /// Where the board cells sit, reported by [BoardView] after a layout.
  BoardGeometry? _geometry;

  /// The one die a finger carries, if any.
  DieDrag? _drag;

  /// True while the board celebrates a finished level.
  bool _finishing = false;

  /// Set while a win is being shown, so one win opens one screen.
  bool _winInProgress = false;

  /// Set when the loss was handled, so one loss deducts one heart.
  bool _loseHandled = false;

  /// True when this loss took a heart and extra moves can refund it.
  bool _lostHeart = false;

  GameController get _controller => ref.read(gameControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Warm the animation files this level can show; never blocks.
    _preloadLottie(widget.level);
    // Starting the level touches a provider, so it waits for the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final saved = await _controller.start(widget.level);
      if (!mounted) return;
      _afterStart(saved);
    });
  }

  void _preloadLottie(int level) {
    ref.read(lottieCacheProvider).preload([
      LottieRole.confettiBurst,
      LottieRole.chestOpen,
      if (level >= 11) LottieRole.coinsBurst,
      if (level >= 11) LottieRole.heartBreak,
    ]);
  }

  void _preloadTutorialHand() {
    ref.read(lottieCacheProvider).preload(const [LottieRole.tutorialHand]);
  }

  /// Sets the tutorial overlays after a start or a resume.
  void _afterStart(InProgressGame? saved) {
    final profile = ref.read(profileProvider);
    if (widget.level == 1 &&
        !profile.level1TutorialSeen &&
        (saved == null || saved.level1TutorialActive) &&
        !_tutorialActive) {
      _preloadTutorialHand();
      setState(() => _tutorialActive = true);
    }
    _maybeStartClearTutorial();
    _syncTutorialFlags();
  }

  void _syncTutorialFlags() {
    _controller.setTutorialFlags(
      level1TutorialActive: _tutorialActive,
      clearDecoysTutorialActive: _clearTutorialActive,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A paused app never leaves a die in the air, and saves right away.
    if (state != AppLifecycleState.resumed) {
      _cancelDrag();
      ref.read(profileProvider.notifier).flush();
    }
  }

  // ---- Drag ---------------------------------------------------------------

  void _reportGeometry(BoardGeometry geometry) => _geometry = geometry;

  void _startDrag({
    required int value,
    required DieKind kind,
    required double size,
    required Offset at,
    Position? from,
    int? trayIndex,
  }) {
    if (ref.read(gameControllerProvider).game == null) return;
    setState(() {
      _drag = DieDrag(
        value: value,
        kind: kind,
        size: size,
        position: at,
        from: from,
        trayIndex: trayIndex,
      );
    });
  }

  void _startBoardDrag(int row, int col, Offset global) {
    final game = ref.read(gameControllerProvider).game;
    if (game == null) return;
    final die = game.dieAt(Position(row, col));
    if (die == null || die.isLocked) return;
    ref.read(gameEventsProvider).dieLifted();
    final cell = _geometry?.cell ?? 48;
    _startDrag(
      value: die.value.value,
      kind: die.isDecoy ? DieKind.decoy : DieKind.normal,
      size: BoardMetrics.dieInCell(cell),
      at: global,
      from: Position(row, col),
    );
  }

  void _startTrayDrag(int index, Offset global) {
    final session = ref.read(gameControllerProvider);
    final game = session.game;
    if (game == null) return;
    final slots = GameStateMapper.map(
      game,
      session.clues,
      hintCell: session.hintCell,
    ).tray.slots;
    if (index < 0 || index >= slots.length) return;
    final slot = slots[index];
    if (slot.isUsedUp) return;
    ref.read(gameEventsProvider).dieLifted();
    setState(() {
      _drag = DieDrag(
        value: slot.value,
        kind: slot.die.kind,
        size: 48,
        position: global,
        trayIndex: index,
      );
    });
  }

  void _moveDrag(Offset at) {
    final drag = _drag;
    if (drag == null) return;
    setState(() => drag.position = at);
  }

  bool _overTray(Offset point) {
    final box = _trayKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    return (box.localToGlobal(Offset.zero) & box.size).contains(point);
  }

  /// The finger lifted: place, move, return to the tray, or let the die fall
  /// back into its own well.
  void _endDrag() {
    final drag = _drag;
    if (drag == null) return;
    final controller = _controller;
    final cell = _geometry?.cellAt(drag.position);
    final from = drag.from;

    if (from != null && _overTray(drag.position)) {
      controller.removeAt(from);
    } else if (cell != null) {
      final target = Position(cell.$1, cell.$2);
      if (from != null) {
        controller.moveTo(from, target);
      } else {
        controller.placeAt(
          DieValue(drag.value),
          target,
          isDecoy: drag.kind == DieKind.decoy,
        );
      }
    }
    _controller.clearLift();
    setState(() => _drag = null);
  }

  void _cancelDrag() {
    if (_drag == null) return;
    _controller.clearLift();
    setState(() => _drag = null);
  }

  @override
  void didUpdateWidget(covariant GamePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // "Next level" reuses this state with a new level number.
    if (oldWidget.level != widget.level) {
      _loseHandled = false;
      _winInProgress = false;
      _preloadLottie(widget.level);
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        if (widget.level != 12) setState(() => _clearTutorialActive = false);
        if (widget.level != 1) setState(() => _tutorialActive = false);
        final saved = await _controller.start(widget.level);
        if (!mounted) return;
        _afterStart(saved);
      });
    }
  }

  Future<void> _restart() async {
    _cancelDrag();
    _loseHandled = false;
    await _controller.restart();
    if (!mounted) return;
    _maybeStartClearTutorial();
    _syncTutorialFlags();
  }

  /// Level 12 runs the forced Clear Decoys tutorial once per player.
  void _maybeStartClearTutorial() {
    if (widget.level != 12) return;
    if (ref.read(profileProvider).clearDecoysTutorialSeen) return;
    if (_clearTutorialActive) return;
    _preloadTutorialHand();
    setState(() => _clearTutorialActive = true);
  }

  void _useClearTutorial() {
    _useBooster(BoosterKind.clearDecoys);
    ref.read(profileProvider.notifier).markClearDecoysTutorialSeen();
    if (mounted) setState(() => _clearTutorialActive = false);
    _syncTutorialFlags();
  }

  /// Up to two NEW chips: the feature's unlock level and the next two.
  /// The newest unlock comes first, so level 12 shows Clear Decoys.
  Widget? _featureRow() {
    final all = SectionFeatureConfig.newAt(widget.level);
    final features = [...all]
      ..sort((a, b) {
        final byLevel = b.unlockLevel.compareTo(a.unlockLevel);
        if (byLevel != 0) return byLevel;
        return all.indexOf(a).compareTo(all.indexOf(b));
      });
    if (features.length > 2) features.removeRange(2, features.length);
    if (features.isEmpty) return null;
    final l10n = context.l10n;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < features.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            NewFeatureChip(name: featureLabel(l10n, features[i].nameKey)),
          ],
        ],
      ),
    );
  }

  void _confirmLeave() {
    ConfirmDialog.show(
      context,
      title: context.l10n.gameLeaveTitle,
      message: context.l10n.gameLeaveBody,
      confirmLabel: context.l10n.gameLeaveConfirm,
      confirmVariant: GameButtonVariant.danger,
      onConfirm: () {
        ref.read(gameEventsProvider).restartOrHomeConfirm();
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
      onConfirm: () {
        ref.read(gameEventsProvider).restartOrHomeConfirm();
        _restart();
      },
    );
  }

  void _useBooster(BoosterKind kind) {
    // A hint spends no inventory: the first one of a level is free and a later
    // one needs the rewarded ad (see the AdMob seam).
    if (kind == BoosterKind.hint) {
      if (ref.read(gameControllerProvider).canUseFreeHint) {
        if (_controller.useHint()) _hintPlaced();
        return;
      }
      showHintAdDialog(
        context,
        onWatchAd: () async {
          final ok = await ref
              .read(rewardedAdServiceProvider)
              .showRewarded(RewardPlacement.hint);
          if (!mounted) return;
          if (!ok) {
            showGameToast(context, context.l10n.toastAdNotAvailable);
            return;
          }
          if (_controller.useHintAfterReward()) _hintPlaced();
        },
      );
      return;
    }

    final profile = ref.read(profileProvider);
    // Clear Decoys: the first use ever is free, later uses consume inventory.
    final freeClear =
        kind == BoosterKind.clearDecoys && !profile.clearDecoysFreeUsed;
    final count = profile.boosterCount(kind);
    if (count <= 0 && !freeClear) {
      showBoosterEmptyDialog(
        context,
        kind: kind,
        onAcquired: () => _useBooster(kind),
      );
      return;
    }

    final controller = _controller;
    final worked = switch (kind) {
      BoosterKind.hint => controller.useHint(),
      BoosterKind.undo => controller.useUndo(),
      BoosterKind.clearDecoys => controller.useClearDecoys(free: freeClear),
      BoosterKind.reveal => controller.useReveal(),
    };
    if (!worked) return;

    if (freeClear) {
      ref.read(profileProvider.notifier).markClearDecoysFreeUsed();
    } else {
      ref.read(economyServiceProvider).consumeBooster(kind);
    }
    final l10n = context.l10n;
    showGameToast(
      context,
      l10n.gameBoosterUsed(boosterName(l10n, kind)),
      tone: GameToastTone.success,
    );
  }

  void _hintPlaced() {
    showGameToast(
      context,
      context.l10n.hintUnlocked,
      tone: GameToastTone.success,
    );
  }

  Future<void> _handleWin(GameSessionState session) async {
    if (_winInProgress) return;
    _winInProgress = true;

    final game = session.game!;
    final stars = LevelScore.stars(
      movesUsed: game.movesUsed,
      parMoves: game.level.parMoves,
    );

    // One atomic profile transaction: stars, level progress, win reward once
    // and a pending chest on chest levels. The saved board is deleted.
    ref.read(economyServiceProvider).completeLevel(session.levelNumber, stars);
    await _controller.clearSaved();
    await ref.read(profileProvider.notifier).flush();

    // Win jingle and the finish-hop haptics live behind one event.
    ref.read(gameEventsProvider).levelFinished(game.dice.length);
    if (!ref.read(settingsProvider).reduceMotion) {
      // Every die hops once before the completed screen covers the board.
      setState(() => _finishing = true);
      await Future<void>.delayed(const Duration(milliseconds: 620));
      if (!mounted) return;
      setState(() => _finishing = false);
    }

    if (!mounted) return;
    // The completed screen draws the level's own dice, or 3, 5, 6.
    final dice = [for (final die in game.dice.values) die.value.value];
    context.go(AppRoutes.levelCompleteFor(session.levelNumber), extra: dice);
  }

  Future<void> _retry() async {
    final level = widget.level;
    final hearts = ref.read(heartsProvider);
    final now = ref.read(clockProvider).now().toUtc();
    if (!HeartRules.canStartLevel(hearts, level, now)) {
      await showNoHeartsDialog(context, level: level, onStart: _restart);
      return;
    }
    await _restart();
  }

  Future<void> _handleLose(GameSessionState session) async {
    if (_loseHandled) return;
    _loseHandled = true;
    ref.read(gameEventsProvider).levelLost();

    // The heart is lost and the saved board deleted together and flushed to
    // disk BEFORE the dialog is drawn, so killing the app on the lose screen
    // cannot undo the loss.
    final heartLost = ref.read(heartsProvider.notifier).loseHeart();
    _lostHeart = heartLost && widget.level >= GameEconomyConfig.firstHeartLevel;
    await _controller.clearSaved();
    await ref.read(profileProvider.notifier).flush();
    if (!mounted) return;

    final hearts = ref.read(heartsProvider);
    final now = ref.read(clockProvider).now().toUtc();
    await LoseDialog.show(
      context,
      hearts: hearts.isUnlimitedAt(now)
          ? GameEconomyConfig.maxHearts
          : hearts.count,
      maxHearts: GameEconomyConfig.maxHearts,
      heartLost: _lostHeart,
      showExtraMoves:
          widget.level >= GameEconomyConfig.firstHeartLevel &&
          !session.extraMovesUsed,
      onRetry: () {
        _retry();
      },
      onWatchAd: _watchExtraMoves,
      onHome: () => context.go(AppRoutes.homePath),
    );
  }

  /// Rewarded ad for "+3 moves": restore the lost board, refund the heart
  /// once (grant id per level attempt), save, and close the dialog.
  Future<bool> _watchExtraMoves() async {
    final session = ref.read(gameControllerProvider);
    if (widget.level < GameEconomyConfig.firstHeartLevel ||
        session.extraMovesUsed) {
      return false;
    }
    final ok = await ref
        .read(rewardedAdServiceProvider)
        .showRewarded(RewardPlacement.extraMoves);
    if (!mounted) return false;
    if (!ok) {
      showGameToast(context, context.l10n.toastAdNotAvailable);
      return false;
    }
    if (!_controller.useExtraMoves()) return false;
    if (_lostHeart) {
      ref
          .read(heartsProvider.notifier)
          .refundHeart(
            grantId: 'extra-moves-${widget.level}-${session.attemptId}',
          );
    }
    _lostHeart = false;
    _loseHandled = false;
    await ref.read(profileProvider.notifier).flush();
    if (!mounted) return false;
    return true;
  }

  static (int, int)? _cell(Position? position) =>
      position == null ? null : (position.row, position.col);

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final hearts = ref.watch(heartsProvider);
    final now = ref.read(clockProvider).now().toUtc();
    final unlimited = hearts.isUnlimitedAt(now);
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
      if (now == GameStatus.lost && before != GameStatus.lost) {
        _handleLose(next);
      }
    });

    final view = game == null
        ? null
        : GameStateMapper.map(game, session.clues, hintCell: session.hintCell);

    int? selectedIndex;
    final selected = session.selectedValue;
    if (view != null && selected != null) {
      final index = view.tray.slots.indexWhere(
        (slot) =>
            slot.value == selected.value &&
            slot.isDecoy == session.selectedIsDecoy,
      );
      if (index >= 0) selectedIndex = index;
    }

    return BackScope(
      routeKey: AppRoutes.gameFor(widget.level),
      onAction: _confirmLeave,
      blocked: _tutorialActive || _clearTutorialActive || _finishing,
      child: GameScaffold(
        background: const FlatBackground(color: GameColors.screenFlat),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        topBar: GameHud(
          title: context.l10n.commonLevelTitle(widget.level),
          moves: game?.movesLeft,
          hearts: unlimited ? null : hearts.count,
          maxHearts: GameEconomyConfig.maxHearts,
          onHome: _confirmLeave,
          onRestart: _confirmRestart,
          features: view == null ? null : _featureRow(),
        ),
        body: view == null
            ? const Center(child: GameLoader(size: 36, color: AppColors.navy))
            : Padding(
                padding: const EdgeInsets.only(top: AppSpacing.lg),
                child: BoardPanel(
                  child: BoardView(
                    board: view.board,
                    finishTrigger: _finishing ? 1 : 0,
                    onCellTap: controller.tapCell,
                    landTrigger: session.landTrigger,
                    placedCell: _cell(session.placedCell),
                    heldCell: _cell(session.heldCell),
                    invalidCell: _cell(session.invalidCell),
                    shakeTrigger: session.shakeTrigger,
                    revealTrigger: session.revealTrigger,
                    onGeometry: _reportGeometry,
                    onCellDragStart: _startBoardDrag,
                    onCellDragUpdate: _moveDrag,
                    onCellDragEnd: _endDrag,
                    dragPoint: _drag?.position,
                    draggedOutCell: _drag?.from == null
                        ? null
                        : (_drag!.from!.row, _drag!.from!.col),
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
                      draggingIndex: _drag?.trayIndex,
                      onSlotDragStart: _startTrayDrag,
                      onSlotDragUpdate: _moveDrag,
                      onSlotDragEnd: _endDrag,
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
                      hints: profile.boosterCount(BoosterKind.hint),
                      undos: profile.boosterCount(BoosterKind.undo),
                      clearDecoys: profile.boosterCount(
                        BoosterKind.clearDecoys,
                      ),
                      reveals: profile.boosterCount(BoosterKind.reveal),
                      buttonSize: 50,
                      allowEmptyTaps: true,
                      level: widget.level,
                      freeHint: session.canUseFreeHint,
                      freeClearDecoys: !profile.clearDecoysFreeUsed,
                      clearDecoysKey: _clearDecoysKey,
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
        floating: _clearTutorialActive
            ? Positioned.fill(
                child: ClearDecoysTutorial(
                  targetKey: _clearDecoysKey,
                  text: context.l10n.gameClearDecoysTutorial,
                  onUse: _useClearTutorial,
                ),
              )
            : _tutorialActive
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
                    ref.read(profileProvider.notifier).markLevel1TutorialSeen();
                    setState(() => _tutorialActive = false);
                    _syncTutorialFlags();
                  },
                ),
              )
            : _dragFloating(),
      ),
    );
  }

  /// The die under the finger: full lift, its own shadow, above everything.
  Widget? _dragFloating() {
    final drag = _drag;
    if (drag == null) return null;
    final size = drag.size;
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            key: const ValueKey<String>('drag-ghost'),
            left: drag.position.dx - size / 2,
            top: drag.position.dy - size * (0.5 + BoardMetrics.fingerLiftRatio),
            width: size,
            height: size,
            child: LiftedDie(
              value: drag.value,
              size: size,
              kind: drag.kind,
              fixedLift: 1,
              showShadow: false,
            ),
          ),
        ],
      ),
    );
  }
}
