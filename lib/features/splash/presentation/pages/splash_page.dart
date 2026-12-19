import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/audio/audio_providers.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/back_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared_widgets/indicators/game_loader.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../rewards/application/daily_reward_controller.dart';
import '../widgets/game_logo.dart';

/// First screen: dice drop over the wordmark, loader below, then home.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  /// Minimum time the brand is on screen.
  static const Duration minimumShow = Duration(milliseconds: 1600);

  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    // Lottie slot: a celebration mark could load here instead of the logo.
    await Future.wait<void>([_preload(), Future<void>.delayed(minimumShow)]);
    if (!mounted || _navigated) return;
    _navigated = true;
    // Home offers the daily calendar once per launch, after the brand screen.
    ref.read(dailyRewardOfferProvider.notifier).request();
    context.go(AppRoutes.homePath);
  }

  /// Preloads audio off the first-frame path. The splash waits for it; any
  /// audio failure is swallowed by the service, so this never blocks the app.
  Future<void> _preload() async {
    await ref.read(audioServiceProvider).preload();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return BackScope(
      routeKey: AppRoutes.splashPath,
      child: GameScaffold(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        body: Column(
          children: [
            const Spacer(flex: 2),
            GameLogo(width: (width * 0.82).clamp(240.0, 360.0)),
            const Spacer(flex: 1),
            const GameLoader(size: 34, color: AppColors.navy),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
