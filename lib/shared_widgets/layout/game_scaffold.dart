import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../backgrounds/game_background.dart';

/// Root layout for every game screen: sky background, safe areas, an optional
/// top bar slot and an optional bottom slot. No AppBar, ever.
class GameScaffold extends StatelessWidget {
  const GameScaffold({
    super.key,
    required this.body,
    this.topBar,
    this.bottom,
    this.floating,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.sm,
    ),
  });

  final Widget body;
  final Widget? topBar;
  final Widget? bottom;
  final Widget? floating;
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
          const GameBackground(),
          SafeArea(
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(bottom: viewInsets.bottom),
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
          ),
          ?floating,
        ],
      ),
    );
  }
}
