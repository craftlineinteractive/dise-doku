import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_durations.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/icon_game_button.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/icons/heart_shape.dart';
import '../../../../shared_widgets/layout/game_top_bar.dart';

/// In-game HUD: home and restart on the left, the level title in the middle,
/// the hearts chip and the moves chip on the right.
///
/// Both chips keep one fixed size, so nothing jumps when a count changes
/// width. The title sits in its own layer, so it stays centred on the screen
/// and not on the space the buttons leave over.
class GameHud extends StatelessWidget {
  const GameHud({
    super.key,
    this.title = 'Level 7',
    this.moves = 24,
    this.hearts = 3,
    this.maxHearts = 5,
    this.onHome,
    this.onRestart,
  });

  final String title;

  /// Moves left, or null for a level with unlimited moves.
  final int? moves;

  final int hearts;
  final int maxHearts;

  final VoidCallback? onHome;
  final VoidCallback? onRestart;

  /// Width the title keeps clear of the buttons and the chips.
  static const double _titleGuard = 104;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GameTopBar(
          leading: [
            IconGameButton(
              icon: AppIconType.home,
              tooltip: 'Home',
              size: 44,
              onPressed: onHome ?? () {},
            ),
            IconGameButton(
              icon: AppIconType.restart,
              tooltip: 'Restart level',
              size: 44,
              onPressed: onRestart ?? () {},
            ),
          ],
          trailing: [
            _HeartsChip(count: hearts, max: maxHearts),
            _MovesChip(moves: moves),
          ],
        ),
        Positioned(
          top: 0,
          bottom: AppSpacing.sm,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _titleGuard),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: AppTextStyles.title.copyWith(color: AppColors.navy),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Heart plus the remaining count, in one fixed pill. The chip pops on change
/// and keeps its width for one digit and for two.
class _HeartsChip extends StatefulWidget {
  const _HeartsChip({required this.count, required this.max});

  final int count;
  final int max;

  @override
  State<_HeartsChip> createState() => _HeartsChipState();
}

class _HeartsChipState extends State<_HeartsChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: AppDurations.fast,
  );

  @override
  void didUpdateWidget(_HeartsChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${widget.count} of ${widget.max} hearts left',
      child: ExcludeSemantics(
        child: SizedBox(
          key: const ValueKey('hud-hearts'),
          width: 64,
          height: 44,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.navy,
              borderRadius: AppRadii.pillAll,
            ),
            child: Center(
              child: AnimatedBuilder(
                animation: _pop,
                builder: (context, child) => Transform.scale(
                  scale: 1 + math.sin(_pop.value * math.pi) * 0.16,
                  child: child,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HeartShape(size: 16, filled: widget.count > 0),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '${widget.count}',
                      maxLines: 1,
                      style: AppTextStyles.number.copyWith(
                        fontSize: 19,
                        height: 1,
                        color: AppColors.textLight,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Number over the word MOVES, in one fixed pill. The number turns amber at
/// three moves and red at none; an unlimited level draws an infinity sign in
/// the same box, so the chip never changes size.
class _MovesChip extends StatelessWidget {
  const _MovesChip({required this.moves});

  final int? moves;

  @override
  Widget build(BuildContext context) {
    final remaining = moves ?? 0;
    final isUnlimited = moves == null;
    final numberColor = isUnlimited
        ? AppColors.textLight
        : remaining <= 0
        ? AppColors.redLight
        : remaining <= 3
        ? AppColors.gold
        : AppColors.textLight;

    return Semantics(
      label: isUnlimited ? 'unlimited moves' : '$remaining moves left',
      child: ExcludeSemantics(
        child: SizedBox(
          key: const ValueKey('hud-moves'),
          width: 46,
          height: 44,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.navy,
              borderRadius: AppRadii.pillAll,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 21,
                  child: Center(
                    child: isUnlimited
                        ? const SizedBox(
                            key: ValueKey('hud-infinity'),
                            width: 20,
                            height: 12,
                            child: CustomPaint(
                              painter: _InfinityPainter(
                                color: AppColors.textLight,
                              ),
                            ),
                          )
                        : TweenAnimationBuilder<int>(
                            tween: IntTween(end: remaining),
                            duration: AppDurations.fast,
                            builder: (context, value, _) => Text(
                              '$value',
                              maxLines: 1,
                              style: AppTextStyles.number.copyWith(
                                fontSize: 19,
                                height: 1,
                                color: numberColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
                Text(
                  'MOVES',
                  maxLines: 1,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 8,
                    height: 1.1,
                    letterSpacing: 0.5,
                    color: AppColors.textLight.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small infinity sign, drawn in code: two rings side by side.
class _InfinityPainter extends CustomPainter {
  const _InfinityPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height * 0.36;
    final path = Path()
      ..addOval(Rect.fromCircle(center: Offset(r * 1.12, size.height / 2), radius: r))
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width - r * 1.12, size.height / 2),
          radius: r,
        ),
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.height * 0.16
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(_InfinityPainter old) => old.color != color;
}
