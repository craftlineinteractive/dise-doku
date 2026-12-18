import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/game_economy_config.dart';
import '../../../../core/purchases/purchase_providers.dart';
import '../../../../core/routing/app_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/buttons/icon_game_button.dart';
import '../../../../shared_widgets/dialogs/no_hearts_dialog.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/indicators/coin_indicator.dart';
import '../../../../shared_widgets/indicators/heart_indicator.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/motion/staggered_entrance.dart';
import '../../../game/data/in_progress_store.dart';
import '../../../game/presentation/widgets/dice_widget.dart';
import '../../../hearts/application/hearts_controller.dart';
import '../../../hearts/domain/heart_rules.dart';
import '../../../profile/application/profile_controller.dart';
import '../../../rewards/application/daily_reward_controller.dart';
import '../../../rewards/presentation/dialogs/daily_reward_dialog.dart';
import '../../../settings/application/settings_controller.dart';
import '../../../splash/presentation/widgets/game_logo.dart';
import '../widgets/home_round_action.dart';

/// Home: wallet, hearts, logo, PLAY, three secondary actions.
/// Progression is linear, so PLAY always opens the current level.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    // The daily calendar opens by itself once per launch, and only when a
    // reward is claimable.
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerDailyReward());
  }

  Future<void> _offerDailyReward() async {
    if (!mounted) return;
    // Only a real launch asks for it: the splash sets the flag.
    if (!ref.read(dailyRewardOfferProvider)) return;
    ref.read(dailyRewardOfferProvider.notifier).consume();
    if (!ref.read(dailyRewardProvider).canClaim) return;
    ref.read(dailyRewardPromptProvider.notifier).markShown();
    // No delay: a pending timer would outlive the page in a test.
    await showDailyRewardDialog(context);
  }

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
    showGameToast(context, context.l10n.homeExitHint);
  }

  Future<void> _play(int level) async {
    final hearts = ref.read(heartsProvider.notifier);
    final now = ref.read(clockProvider).now().toUtc();
    final synced = hearts.sync();
    var allowed = HeartRules.canStartLevel(synced, level, now);
    // A saved game in progress resumes without a heart.
    if (!allowed) {
      final saved = await ref.read(inProgressStoreProvider).load();
      if (!mounted) return;
      allowed = saved != null && saved.level == level && !saved.game.isOver;
    }
    if (allowed) {
      if (mounted) context.openLevel(level);
      return;
    }
    await showNoHeartsDialog(
      context,
      level: level,
      onStart: () {
        if (mounted) context.openLevel(level);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final ownsNoAds = ref.watch(ownedEntitlementsProvider).contains('remove_ads');
    final hearts = ref.watch(heartsProvider);
    // One tick per second while home is on screen and in the foreground.
    ref.watch(heartTickerProvider);
    final now = ref.watch(clockProvider).now().toUtc();
    final level = profile.currentLevel > GameEconomyConfig.totalLevels
        ? GameEconomyConfig.totalLevels
        : profile.currentLevel;
    final animate = !ref.watch(
      settingsProvider.select((s) => s.reduceMotion),
    );
    final width = MediaQuery.sizeOf(context).width;
    final logoHeight = (width * 0.40).clamp(132.0, 190.0);
    final unlimited = hearts.isUnlimitedAt(now);
    final timerText = unlimited || hearts.isFull
        ? null
        : HeartRules.formatCountdown(
            HeartRules.timeToNext(hearts, now) ??
                GameEconomyConfig.heartRefillInterval,
          );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: GameScaffold(
        topBar: Row(
          children: [
            CoinIndicator(value: profile.coins, iconSize: 16),
            const Spacer(),
            HeartIndicator(
              count: unlimited ? GameEconomyConfig.maxHearts : hearts.count,
              max: GameEconomyConfig.maxHearts,
              unlimited: unlimited,
              timerText: timerText,
              size: 18,
            ),
            const SizedBox(width: AppSpacing.sm),
            IconGameButton(
              icon: AppIconType.settings,
              tooltip: context.l10n.homeSettings,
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
              // One boundary for the logo and its dice: a single layer.
              child: RepaintBoundary(
                child: SizedBox(
                  height: logoHeight,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _FloatingDice(animate: animate),
                      GameLogo(
                        width: (width * 0.76).clamp(220.0, 330.0),
                        showDice: false,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Spacer(flex: 1),
            StaggeredEntrance(
              index: 1,
              animate: animate,
              child: _PlayBlock(
                level: level,
                onPressed: () => _play(level),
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
                    label: context.l10n.homeReward,
                    showDot: ref.watch(
                      dailyRewardProvider.select((s) => s.canClaim),
                    ),
                    onPressed: () => showDailyRewardDialog(context),
                  ),
                  HomeRoundAction(
                    icon: AppIconType.shop,
                    label: context.l10n.homeShop,
                    onPressed: () => context.goShop(),
                  ),
                  if (!ownsNoAds)
                    HomeRoundAction(
                      icon: AppIconType.noAds,
                      label: context.l10n.homeNoAds,
                      onPressed: () => context.goShop(
                        tab: 'special',
                        product: 'remove_ads',
                      ),
                    ),
                ],
              ),
            ),
            const Spacer(flex: 1),
          ],
        ),
      ),
    );
  }
}

class _PlayBlock extends StatelessWidget {
  const _PlayBlock({
    required this.level,
    required this.onPressed,
  });

  final int level;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // No idle pulse on purpose: the button still bounces when pressed, and the
    // only looping animation left on this screen is the three dice.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 240,
          child: GameButton(
            label: context.l10n.homePlay,
            size: GameButtonSize.large,
            expand: true,
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          context.l10n.commonLevelTitle(level),
          maxLines: 1,
          style: AppTextStyles.title.copyWith(color: AppColors.navy),
        ),
      ],
    );
  }
}

/// Three flat dice that bob in place. One controller, no per-die state.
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
      (value: 2, align: Alignment(-1, -0.75), phase: 0.0, size: 42.0),
      (value: 6, align: Alignment(1, -0.35), phase: 1.4, size: 36.0),
      (value: 4, align: Alignment(0.72, 0.85), phase: 2.6, size: 32.0),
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
                    angle:
                        math.sin(_curve.value * math.pi * 2 + die.phase) * 0.08,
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
