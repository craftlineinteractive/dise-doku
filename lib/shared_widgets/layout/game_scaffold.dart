import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../ads/banner_slot.dart';
import '../backgrounds/game_background.dart';

/// Root layout for every game screen: sky background, safe areas, an optional
/// top bar slot, the body, an optional bottom slot and the reserved banner
/// area. No AppBar, ever.
class GameScaffold extends StatelessWidget {
  const GameScaffold({
    super.key,
    required this.body,
    this.topBar,
    this.bottom,
    this.floating,
    this.showBanner = true,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.sm,
    ),
    this.background = const GameBackground(),
  });

  final Widget body;
  final Widget? topBar;
  final Widget? bottom;
  final Widget? floating;

  /// Full-screen backdrop. The game screen passes a flat one.
  final Widget background;

  /// The banner area is reserved on every screen except the splash.
  final bool showBanner;

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.viewInsetsOf(context);

    // Without this, `Text` outside a Material falls back to MaterialApp's
    // error style (red monospace with a yellow double underline).
    return DefaultTextStyle(
      style: AppTextStyles.body,
      child: Stack(
        fit: StackFit.expand,
        children: [
          background,
          SafeArea(
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(bottom: viewInsets.bottom),
              // The banner sits outside the page padding: the real ad is
              // edge to edge, so the slot is flush left, right and bottom.
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: padding,
                      child: Column(
                        children: [
                          ?topBar,
                          Expanded(child: body),
                          ?bottom,
                        ],
                      ),
                    ),
                  ),
                  if (showBanner) const BannerSlot(),
                ],
              ),
            ),
          ),
          ?floating,
        ],
      ),
    );
  }
}
