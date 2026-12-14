import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_durations.dart';
import '../../../../core/theme/app_game_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/icon_game_button.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/icons/heart_shape.dart';

/// In-game HUD.
///
/// First row: home and restart on the left, the level title centred on the
/// screen, the moves chip on the right. Second row: the hearts pill, aligned
/// with the home button.
///
/// The title sits in its own layer, so it stays centred on the screen and not
/// on the space the buttons leave over. Both chips keep one fixed size, so
/// nothing jumps when a count changes width.
class GameHud extends StatelessWidget {
  const GameHud({
    super.key,
    required this.title,
    this.moves = 24,
    this.hearts = 3,
    this.maxHearts = 5,
    this.onHome,
    this.onRestart,
    this.features,
  });

  final String title;

  /// Moves left, or null for a level with unlimited moves.
  final int? moves;

  /// Hearts left, or null when hearts are unlimited.
  final int? hearts;

  final int maxHearts;

  final VoidCallback? onHome;
  final VoidCallback? onRestart;

  /// The NEW feature chips, in a centered row directly under the hearts.
  final Widget? features;

  static const double _controlSize = 44;

  /// Width the title keeps clear of the buttons and the chip.
  static const double _titleGuard = 104;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            Row(
              children: [
                IconGameButton(
                  icon: AppIconType.home,
                  tooltip: context.l10n.commonHome,
                  size: _controlSize,
                  softEdge: true,
                  onPressed: onHome ?? () {},
                ),
                const SizedBox(width: AppSpacing.sm),
                IconGameButton(
                  icon: AppIconType.restart,
                  tooltip: context.l10n.gameRestartTooltip,
                  size: _controlSize,
                  softEdge: true,
                  onPressed: onRestart ?? () {},
                ),
                const Spacer(),
                _MovesChip(
                  moves: moves,
                  width: width * 0.16,
                  height: width * 0.11,
                ),
              ],
            ),
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _titleGuard,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        maxLines: 1,
                        style: AppTextStyles.title.copyWith(
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _HeartsChip(count: hearts, max: maxHearts),
        ),
        if (features != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Center(child: features),
        ],
      ],
    );
  }
}

/// Heart plus the remaining count, in one fixed white pill. The chip pops on
/// change and keeps its width for one digit and for two.
class _HeartsChip extends StatefulWidget {
  const _HeartsChip({required this.count, required this.max});

  /// Null means hearts are unlimited.
  final int? count;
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
    final isUnlimited = widget.count == null;
    final label = isUnlimited
        ? context.l10n.gameUnlimitedHearts
        : context.l10n.gameHeartsLeft(widget.count!, widget.max);

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: SizedBox(
          key: const ValueKey('hud-hearts'),
          width: 62,
          height: 30,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.white,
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
                    const HeartShape(size: 17),
                    const SizedBox(width: AppSpacing.xs),
                    if (isUnlimited)
                      const SizedBox(
                        key: ValueKey('hud-hearts-infinity'),
                        width: 18,
                        height: 11,
                        child: CustomPaint(
                          painter: _InfinityPainter(color: AppColors.navy),
                        ),
                      )
                    else
                      Text(
                        '${widget.count}',
                        maxLines: 1,
                        style: AppTextStyles.number.copyWith(
                          fontSize: 17,
                          height: 1,
                          color: AppColors.navy,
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

/// Number over the word MOVES, in one wide fixed chip. The number turns amber
/// at three moves and red at none; an unlimited level draws an infinity sign
/// in the same box, so the chip never changes size.
class _MovesChip extends StatelessWidget {
  const _MovesChip({
    required this.moves,
    required this.width,
    required this.height,
  });

  final int? moves;
  final double width;
  final double height;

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
      label: isUnlimited
          ? context.l10n.gameUnlimitedMoves
          : context.l10n.gameMovesLeft(remaining),
      child: ExcludeSemantics(
        child: SizedBox(
          key: const ValueKey('hud-moves'),
          width: width,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: GameColors.hudChip,
              borderRadius: BorderRadius.circular(height * 0.28),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: height * 0.5,
                  child: Center(
                    child: isUnlimited
                        ? SizedBox(
                            key: const ValueKey('hud-infinity'),
                            width: width * 0.42,
                            height: height * 0.28,
                            child: const CustomPaint(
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
                                fontSize: height * 0.5,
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
                  context.l10n.gameMovesCaption,
                  maxLines: 1,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: height * 0.19,
                    height: 1.1,
                    letterSpacing: 0.6,
                    color: AppColors.textLight.withValues(alpha: 0.82),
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
      ..addOval(
        Rect.fromCircle(center: Offset(r * 1.12, size.height / 2), radius: r),
      )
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
