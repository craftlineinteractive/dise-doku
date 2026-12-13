import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../l10n/locale_override.dart';

/// Three bouncing dice dots with a rounded-square silhouette.
class GameLoader extends StatefulWidget {
  const GameLoader({
    super.key,
    this.size = 40,
    this.color = AppColors.navy,
  });

  final double size;
  final Color color;

  @override
  State<GameLoader> createState() => _GameLoaderState();
}

class _GameLoaderState extends State<GameLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = widget.size * 0.22;

    return Semantics(
      label: context.l10n.commonLoading,
      child: RepaintBoundary(
        child: SizedBox(
          width: dot * 5,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 3; i++)
                  Transform.translate(
                    offset: Offset(
                      0,
                      -math.sin(
                            ((_controller.value + i * 0.22) % 1) * math.pi,
                          ) *
                          widget.size *
                          0.22,
                    ),
                    child: Container(
                      width: dot,
                      height: dot,
                      decoration: BoxDecoration(
                        color: widget.color,
                        borderRadius:
                            BorderRadius.circular(AppRadii.badge * 0.2),
                      ),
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
