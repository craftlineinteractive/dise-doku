import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ads/ads_providers.dart';
import '../../../../core/ads/interstitial_policy.dart';
import '../../../../core/feedback/app_game_events.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/back_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_game_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/backgrounds/flat_background.dart';
import '../../../../shared_widgets/dialogs/reward_dialog.dart';
import '../../../../shared_widgets/feedback/confetti_layer.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/lottie/game_lottie.dart';
import '../../../../shared_widgets/lottie/lottie_cache.dart';
import '../../../../shared_widgets/lottie/lottie_role.dart';
import '../../../../shared_widgets/panels/game_panel.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../shared_widgets/dialogs/no_hearts_dialog.dart';
import '../../../hearts/application/hearts_controller.dart';
import '../../../hearts/domain/heart_rules.dart';
import '../../../profile/application/economy_service.dart';
import '../../../profile/application/profile_controller.dart';
import '../../../rewards/data/chest_rewards.dart';
import '../../../rewards/presentation/widgets/chest_art.dart';
import '../../../settings/application/settings_controller.dart';
import '../../data/level_repository.dart';
import '../widgets/dice_widget.dart';

/// The full screen after a won level: huge number, bouncing dice, chest bar,
/// Continue and Home. It replaces the old win dialog.
class LevelCompletePage extends ConsumerStatefulWidget {
  const LevelCompletePage({
    super.key,
    required this.level,
    this.dice = const [],
  });

  final int level;

  /// Faces of the level's dice, from the game page. 3, 5, 6 if empty.
  final List<int> dice;

  @override
  ConsumerState<LevelCompletePage> createState() => _LevelCompletePageState();
}

class _LevelCompletePageState extends ConsumerState<LevelCompletePage>
    with TickerProviderStateMixin {
  late final AnimationController _diceIn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final AnimationController _chestBob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  bool _opening = false;
  bool _leaving = false;

  /// True while the Lottie chest plays its one-shot open animation.
  bool _playChest = false;

  @override
  void initState() {
    super.initState();
    final reduceMotion = ref.read(settingsProvider).reduceMotion;
    if (reduceMotion) {
      _diceIn.value = 1;
    } else {
      _diceIn.forward();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _startChestBob());
  }

  void _startChestBob() {
    if (!mounted) return;
    if (ref.read(settingsProvider).reduceMotion) return;
    if (_chestReady) _chestBob.repeat(reverse: true);
  }

  @override
  void dispose() {
    _diceIn.dispose();
    _chestBob.dispose();
    _open.dispose();
    super.dispose();
  }

  bool get _isLastLevel => widget.level >= totalLevels;

  bool get _chestReady {
    if (!ChestRewards.isChestLevel(widget.level)) return false;
    return ref.read(profileProvider).pendingChests > 0;
  }

  List<int> get _dice {
    final values = widget.dice.take(3).toList();
    const fallback = [3, 5, 6];
    for (var i = values.length; i < 3; i++) {
      values.add(fallback[i]);
    }
    return values;
  }

  Future<void> _home() => _leave(toHome: true);

  Future<void> _continue() async {
    final next = widget.level + 1;
    // Starting a level from 11 up needs a heart.
    final hearts = ref.read(heartsProvider);
    final now = ref.read(clockProvider).now().toUtc();
    if (!HeartRules.canStartLevel(hearts, next, now)) {
      await showNoHeartsDialog(
        context,
        level: next,
        onStart: () {
          if (mounted) context.go(AppRoutes.gameFor(next));
        },
      );
      if (mounted) _leaving = false;
      return;
    }
    await _leave(toHome: false, next: next);
  }

  /// Leaving the completed screen is the only interstitial moment.
  ///
  /// One navigation exactly once, even if a callback fires twice. No ads when
  /// the next-level heart check opens NoHeartsDialog.
  Future<void> _leave({required bool toHome, int? next}) async {
    if (_leaving) return;
    _leaving = true;
    final service = ref.read(interstitialServiceProvider);
    final now = ref.read(clockProvider).now().toUtc();
    final profile = ref.read(profileProvider);
    final show = shouldShowInterstitial(
      adsAllowed: ref.read(adsGateProvider).adsAllowed,
      level: widget.level,
      completedSinceLast: profile.completedSinceInterstitial,
      nowUtc: now,
      lastInterstitialUtc: utcFromMillis(profile.lastInterstitialUtcMillis),
      lastRewardedEndedUtc: ref.read(rewardedAdServiceProvider).lastEndedUtc,
      firstLaunchUtc: utcFromMillis(profile.firstLaunchUtcMillis),
      interstitialsToday: profile.interstitialsToday,
      interstitialsDate: profile.interstitialsDate,
      adReady: service.isReady,
    );
    if (show) {
      try {
        await service.show();
      } catch (_) {}
      if (!mounted) return;
      await ref.read(profileProvider.notifier).recordInterstitial(now);
      if (!mounted) return;
    } else if (ref.read(adsGateProvider).adsAllowed && !service.isReady) {
      unawaited(service.preload());
    }
    if (toHome) {
      context.go(AppRoutes.homePath);
    } else {
      context.go(AppRoutes.gameFor(next ?? widget.level + 1));
    }
  }

  Future<void> _openChest() async {
    if (_opening) return;
    if (!ChestRewards.isChestLevel(widget.level)) return;
    if (ref.read(profileProvider).pendingChests <= 0) return;

    _chestBob.stop();
    setState(() => _opening = true);
    final composition = ref.read(forceLottieFallbackProvider)
        ? null
        : await ref.read(lottieCacheProvider).composition(LottieRole.chestOpen);
    if (!mounted) return;
    if (composition != null) {
      // The one-shot Lottie plays; the reward opens from onCompleted.
      setState(() => _playChest = true);
      return;
    }
    // Fallback: the existing code-drawn open animation, same timing as before.
    if (!ref.read(settingsProvider).reduceMotion) {
      await _open.forward(from: 0);
    }
    if (!mounted) return;
    await _finishChestOpen();
  }

  void _onChestLottieCompleted() {
    if (!mounted || !_opening || !_playChest) return;
    _finishChestOpen();
  }

  Future<void> _finishChestOpen() async {
    // One atomic transaction: consumes one pending chest, credits the reward
    // and increments chestsOpened.
    final result = ref.read(economyServiceProvider).openChest(widget.level);
    if (result is! Success) {
      if (mounted) setState(() => _opening = false);
      return;
    }
    final reward = ChestRewards.forChest(ChestRewards.numberFor(widget.level));
    if (!mounted) return;
    final includesCoins = reward.coins > 0;
    ref.read(gameEventsProvider).rewardClaimed(includesCoins: includesCoins);
    if (includesCoins) ref.read(gameEventsProvider).coinsEarned();
    await RewardDialog.show(
      context,
      title: context.l10n.chestTitle,
      amount: '+${reward.coins}',
      coinBurst: includesCoins,
      claimLabel: context.l10n.commonGotIt,
    );
    if (!mounted) return;
    setState(() {
      _opening = false;
      _playChest = false;
    });
    // The next bar starts right away.
    _startChestBob();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = ref.watch(profileProvider);
    final chestReady =
        ChestRewards.isChestLevel(widget.level) && profile.pendingChests > 0;
    final opened =
        ChestRewards.isChestLevel(widget.level) &&
        !chestReady &&
        profile.chestsOpened >= ChestRewards.numberFor(widget.level);

    return BackScope(
      routeKey: AppRoutes.levelCompleteFor(widget.level),
      onAction: _home,
      blocked: _leaving,
      child: GameScaffold(
        background: const FlatBackground(color: GameColors.screenFlat),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _Header(level: widget.level),
                      _DiceParade(
                        values: _dice,
                        animation: _diceIn,
                        reduceMotion: ref.watch(
                          settingsProvider.select((s) => s.reduceMotion),
                        ),
                      ),
                      _ChestCard(
                        level: widget.level,
                        opened: opened,
                        ready: chestReady,
                        bob: _chestBob,
                        openProgress: _open,
                        playLottie: _playChest,
                        onLottieCompleted: _onChestLottieCompleted,
                        onTap: chestReady ? _openChest : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_isLastLevel)
                        Text(
                          l10n.allLevelsCompleted,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.navy,
                          ),
                        )
                      else
                        GameButton(
                          label: l10n.levelContinue,
                          expand: true,
                          onPressed: _continue,
                          semanticLabel: l10n.winNextLevelSemantics(
                            widget.level + 1,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _home,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Text(
                            l10n.commonHome,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.navy.withValues(alpha: 0.7),
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.navy.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // One-shot confetti across the top area, above the content.
            Positioned(
              top: -AppSpacing.sm,
              left: -AppSpacing.lg,
              right: -AppSpacing.lg,
              height: 220,
              child: GameLottie(
                key: const ValueKey('level-complete-confetti'),
                role: LottieRole.confettiBurst,
                fallbackBuilder: (_) => const ConfettiLayer(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The huge number, the word "Completed" and code-drawn celebration marks.
class _Header extends StatelessWidget {
  const _Header({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _ConfettiPainter()),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$level',
                  maxLines: 1,
                  style: AppTextStyles.titleGiant.copyWith(
                    fontSize: 68,
                    color: AppColors.navy,
                  ),
                ),
              ),
              Text(
                context.l10n.levelCompleteWord,
                maxLines: 1,
                style: AppTextStyles.title.copyWith(color: AppColors.navy),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Three dice from the level, tilted and overlapping, bouncing in with a
/// short stagger. One controller and one repaint boundary.
class _DiceParade extends StatelessWidget {
  const _DiceParade({
    required this.values,
    required this.animation,
    required this.reduceMotion,
  });

  final List<int> values;
  final Animation<double> animation;
  final bool reduceMotion;

  static const double _die = 56;
  static const double _step = 48;
  static const List<double> _tilt = [-0.16, 0.08, 0.18];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, _) => Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: GameLottie(
                  key: const ValueKey('level-complete-sparkles'),
                  role: LottieRole.sparkles,
                  fallbackBuilder: (_) =>
                      const CustomPaint(painter: _SparklesPainter()),
                ),
              ),
              for (var i = 0; i < values.length; i++)
                Transform.translate(
                  offset: Offset((i - 1) * _step, _bounce(i)),
                  child: Transform.rotate(
                    angle: _tilt[i],
                    child: DiceWidget(value: values[i], size: _die),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  double _bounce(int index) {
    if (reduceMotion) return 0;
    final start = index * 0.14;
    final t = ((animation.value - start) / (1 - start)).clamp(0.0, 1.0);
    // Arc up, then settle.
    final arc = math.sin(t * math.pi) * (1 - t * 0.35);
    return -arc * 34;
  }
}

/// "A chest every 10 levels", the chest, the flat bar and its status.
class _ChestCard extends StatelessWidget {
  const _ChestCard({
    required this.level,
    required this.opened,
    required this.ready,
    required this.bob,
    required this.openProgress,
    required this.playLottie,
    required this.onLottieCompleted,
    required this.onTap,
  });

  final int level;
  final bool opened;
  final bool ready;
  final Animation<double> bob;
  final Animation<double> openProgress;
  final bool playLottie;
  final VoidCallback onLottieCompleted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locked = ChestRewards.isLocked(level);
    final fill = ChestRewards.fillFor(level, opened: opened);
    // A ready chest counts the whole bar; after it opens the next bar starts.
    final remaining = ready || ChestRewards.isChestLevel(level)
        ? ChestRewards.levelsPerChest
        : ChestRewards.levelsToChest(level);

    final String status;
    if (locked) {
      status = l10n.chestLocked(ChestRewards.featureLevel);
    } else if (ready) {
      status = l10n.chestTapToOpen;
    } else {
      status = l10n.chestLevelsToChest(remaining);
    }

    // First frame is the idle chest; one shot plays on "Tap to open".
    // The code-drawn ChestArt and the _open scale are the fallback.
    Widget chest = GameLottie(
      key: const ValueKey('chest-open-lottie'),
      role: LottieRole.chestOpen,
      play: playLottie,
      width: 54,
      height: 54,
      onCompleted: onLottieCompleted,
      fallbackBuilder: (_) => const ChestArt(size: 54),
    );
    if (ready) {
      chest = AnimatedBuilder(
        animation: Listenable.merge([bob, openProgress]),
        builder: (context, child) => Transform.scale(
          scale:
              1 +
              0.08 * math.sin(bob.value * math.pi) +
              openProgress.value * 0.1,
          child: Transform.translate(
            offset: Offset(0, -6 * math.sin(bob.value * math.pi)),
            child: child,
          ),
        ),
        child: chest,
      );
    }
    if (locked) {
      chest = Opacity(opacity: 0.45, child: chest);
    }
    if (onTap != null) {
      chest = GestureDetector(
        key: const ValueKey('chest-tap'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Semantics(button: true, label: status, child: chest),
      );
    }

    return GamePanel(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.chestEveryTen,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.navy.withValues(alpha: 0.75),
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              chest,
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: AppRadii.pillAll,
                      child: SizedBox(
                        height: 10,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ColoredBox(
                              color: AppColors.panelGrey,
                              child: const SizedBox.expand(),
                            ),
                            FractionallySizedBox(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: fill.clamp(0, 1),
                              child: const ColoredBox(
                                color: AppColors.gold,
                                child: SizedBox.expand(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      status,
                      maxLines: 2,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.navy.withValues(
                          alpha: locked ? 0.55 : 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Flat confetti pieces, stars and circles behind the level number.
class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    const colors = [
      AppColors.gold,
      AppColors.green,
      AppColors.navy,
      AppColors.goldLight,
    ];
    const spots = [
      (0.08, 0.22, 7.0, 0),
      (0.17, 0.66, 5.0, 1),
      (0.27, 0.18, 4.0, 2),
      (0.74, 0.2, 6.0, 1),
      (0.86, 0.58, 5.0, 3),
      (0.93, 0.3, 4.0, 0),
      (0.66, 0.78, 3.5, 2),
      (0.34, 0.84, 4.0, 3),
    ];

    for (final spot in spots) {
      final center = Offset(spot.$1 * size.width, spot.$2 * size.height);
      paint.color = colors[spot.$4 % colors.length];
      if (spot.$4.isEven) {
        canvas.drawCircle(center, spot.$3, paint);
      } else {
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(spot.$1 * math.pi);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: spot.$3 * 2, height: 3),
            const Radius.circular(1),
          ),
          paint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}

/// Small rays and floating dots around the dice.
class _SparklesPainter extends CustomPainter {
  const _SparklesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final ray = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.35)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final angle = i * math.pi / 5;
      final from = center + Offset(math.cos(angle), math.sin(angle)) * 46;
      final to = center + Offset(math.cos(angle), math.sin(angle)) * 60;
      canvas.drawLine(from, to, ray);
    }
    final dot = Paint()..color = AppColors.navy.withValues(alpha: 0.25);
    for (var i = 0; i < 6; i++) {
      final angle = i * math.pi / 3 + 0.4;
      final at = center + Offset(math.cos(angle), math.sin(angle)) * 34;
      canvas.drawCircle(at, 2.2, dot);
    }
  }

  @override
  bool shouldRepaint(_SparklesPainter old) => false;
}
