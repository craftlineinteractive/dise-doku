import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_curves.dart';
import '../../../../core/theme/app_durations.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../game/presentation/widgets/dice_widget.dart';

/// Flat wordmark: three dice drop and settle over the "DiceDoku" title.
/// Used by the splash and the home screen.
class GameLogo extends StatefulWidget {
  const GameLogo({
    super.key,
    required this.width,
    this.animate = true,
    this.showDice = true,
  });

  final double width;
  final bool animate;
  final bool showDice;

  @override
  State<GameLogo> createState() => _GameLogoState();
}

class _GameLogoState extends State<GameLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: AppDurations.dialog * 3,
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _drop.forward();
    } else {
      _drop.value = 1;
    }
  }

  @override
  void dispose() {
    _drop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.width;
    final diceSize = width * 0.17;

    return Semantics(
      label: 'DiceDoku',
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.showDice)
                SizedBox(
                  height: diceSize * 1.35,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _DroppingDie(
                        controller: _drop,
                        index: 0,
                        size: diceSize,
                        value: 1,
                      ),
                      const SizedBox(width: 10),
                      _DroppingDie(
                        controller: _drop,
                        index: 1,
                        size: diceSize,
                        value: 5,
                      ),
                      const SizedBox(width: 10),
                      _DroppingDie(
                        controller: _drop,
                        index: 2,
                        size: diceSize,
                        value: 3,
                      ),
                    ],
                  ),
                ),
              SizedBox(height: width * 0.02),
              Text(
                'DiceDoku',
                maxLines: 1,
                style: AppTextStyles.titleGiant.copyWith(
                  fontSize: width * 0.135,
                  color: AppColors.navy,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DroppingDie extends StatelessWidget {
  const _DroppingDie({
    required this.controller,
    required this.index,
    required this.size,
    required this.value,
  });

  final AnimationController controller;
  final int index;
  final double size;
  final int value;

  @override
  Widget build(BuildContext context) {
    final start = index * 0.14;
    final curved = CurvedAnimation(
      parent: controller,
      curve: Interval(start, math.min(1, start + 0.55), curve: AppCurves.bounce),
    );

    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        final t = curved.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, -size * 2.2 * (1 - t)),
            child: Transform.rotate(
              angle: (1 - t) * 0.5 * (index.isEven ? -1 : 1),
              child: child,
            ),
          ),
        );
      },
      child: DiceWidget(value: value, size: size),
    );
  }
}
