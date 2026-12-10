import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/routing/app_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/buttons/icon_game_button.dart';
import '../../../../shared_widgets/dialogs/no_hearts_dialog.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/indicators/coin_indicator.dart';
import '../../../../shared_widgets/indicators/heart_indicator.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/motion/staggered_entrance.dart';
import '../../../../shared_widgets/typography/outlined_text.dart';
import '../../../game/presentation/widgets/dice_widget.dart';
import '../../../rewards/data/mock/daily_reward_mock.dart';
import '../../../rewards/presentation/dialogs/daily_reward_dialog.dart';
import '../../../settings/data/mock/settings_mock.dart';
import '../../data/mock/player_mock.dart';
import '../widgets/home_round_action.dart';
import '../../../splash/presentation/widgets/game_logo.dart';

/// Home: wallet, hearts, logo, PLAY, secondary actions.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  DateTime? _lastBackPress;

  Future<void> _handleBack() async {
    final now = DateTime.now();
    final isSecond = _lastBackPress != null &&
        now.difference(_lastBackPress!) < const Duration(seconds: 2);
    if (isSecond) {
      await SystemNavigator.pop();
      return;
    }
    _lastBackPress = now;
    if (!mounted) return;
    showGameToast(context, 'Press back again to exit');
  }

  void _play(int level, int hearts, String nextHeartText) {
    if (hearts <= 0) {
      showNoHeartsDialog(
        context,
        hearts: hearts,
        timerText: 'Next heart in $nextHeartText',
        onWatchAd: () => showGameToast(context, 'Ad flow not connected yet'),
        onRefill: () => showGameToast(context, 'Shop not connected yet'),
      );
      return;
    }
    context.openLevel(level);
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(playerMockProvider);
    final animate = !ref.watch(
      settingsMockProvider.select((s) => s.reduceMotion),
    );
    final level = ref.watch(currentLevelProvider);
    final width = MediaQuery.sizeOf(context).width;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: GameScaffold(
        topBar: Row(
          children: [
            CoinIndicator(value: player.coins, iconSize: 16),
            const Spacer(),
            HeartIndicator(
              count: player.hearts,
              max: player.maxHearts,
              timerText: player.nextHeartText,
              size: 18,
            ),
            const SizedBox(width: AppSpacing.sm),
            IconGameButton(
              icon: AppIconType.settings,
              tooltip: 'Settings',
              size: 48,
              onPressed: () => context.goSettings(),
            ),
          ],
        ),
        body: Column(
          children: [
            const Spacer(flex: 2),
            StaggeredEntrance(
              index: 0,
              animate: animate,
              child: SizedBox(
                height: (width * 0.42).clamp(150.0, 210.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _FloatingDice(animate: animate),
                    GameLogo(
                      width: (width * 0.78).clamp(230.0, 340.0),
                      showDice: false,
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(flex: 1),
            StaggeredEntrance(
              index: 1,
              animate: animate,
              child: _PlayBlock(
                level: level,
                onPressed: () => _play(
                  level,
                  player.hearts,
                  player.nextHeartText,
                ),
              ),
            ),
            const Spacer(flex: 1),
            StaggeredEntrance(
              index: 2,
              animate: animate,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  HomeRoundAction(
                    icon: AppIconType.gift,
                    label: 'Reward',
                    showDot: ref.watch(
                      dailyRewardMockProvider.select((s) => s.canClaim),
                    ),
                    onPressed: () => showDailyRewardDialog(context),
                  ),
                  HomeRoundAction(
                    icon: AppIconType.shop,
                    label: 'Shop',
                    onPressed: () => context.goShop(),
                  ),
                  HomeRoundAction(
                    icon: AppIconType.noAds,
                    label: 'No ads',
                    onPressed: () => context.goShop(),
                  ),
                ],
              ),
            ),
            const Spacer(flex: 1),
            Text(
              'v1.0.0 · mock build',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.navy.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayBlock extends StatefulWidget {
  const _PlayBlock({required this.level, required this.onPressed});

  final int level;
  final VoidCallback onPressed;

  @override
  State<_PlayBlock> createState() => _PlayBlockState();
}

class _PlayBlockState extends State<_PlayBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final pulse = math.sin(_controller.value * math.pi) * 0.02;
              return Transform.scale(scale: 1 + pulse, child: child);
            },
            child: SizedBox(
              width: 240,
              child: GameButton(
                label: 'PLAY',
                size: GameButtonSize.large,
                expand: true,
                onPressed: widget.onPressed,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedText(
          'Level ${widget.level}',
          style: AppTextStyles.title.copyWith(color: AppColors.textLight),
          strokeWidth: 3,
          maxLines: 1,
        ),
      ],
    );
  }
}

/// Three decorative dice that bob in place. One controller, no per-die state.
class _FloatingDice extends StatefulWidget {
  const _FloatingDice({required this.animate});

  final bool animate;

  @override
  State<_FloatingDice> createState() => _FloatingDiceState();
}

class _FloatingDiceState extends State<_FloatingDice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate) return const SizedBox.shrink();

    const dice = [
      (value: 2, align: Alignment(-1, -0.7), phase: 0.0, size: 40.0),
      (value: 6, align: Alignment(1, -0.3), phase: 1.4, size: 34.0),
      (value: 4, align: Alignment(0.7, 0.9), phase: 2.6, size: 30.0),
    ];

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _curve,
        builder: (context, _) => Stack(
          children: [
            for (final die in dice)
              Align(
                alignment: die.align,
                child: Transform.translate(
                  offset: Offset(
                    0,
                    math.sin(_curve.value * math.pi * 2 + die.phase) * 8,
                  ),
                  child: Transform.rotate(
                    angle: math.sin(_curve.value * math.pi * 2 + die.phase) *
                        0.08,
                    child: DiceWidget(value: die.value, size: die.size),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
