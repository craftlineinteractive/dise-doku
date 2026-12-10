import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/feedback/ui_feedback_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/buttons/pressable.dart';

/// Round secondary action on the home screen: circular chunky face, icon,
/// label under it and an optional red dot for something claimable.
class HomeRoundAction extends ConsumerStatefulWidget {
  const HomeRoundAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.showDot = false,
    this.size = 58,
  });

  final AppIconType icon;
  final String label;
  final VoidCallback onPressed;
  final bool showDot;
  final double size;

  @override
  ConsumerState<HomeRoundAction> createState() => _HomeRoundActionState();
}

class _HomeRoundActionState extends ConsumerState<HomeRoundAction>
    with
        SingleTickerProviderStateMixin,
        PressableScale<HomeRoundAction>,
        PressableSink<HomeRoundAction> {
  @override
  void initState() {
    super.initState();
    initPressable();
  }

  @override
  void dispose() {
    disposePressable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;

    return Semantics(
      button: true,
      label: widget.label,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => pressDown(),
          onTapUp: (_) => pressUp(),
          onTapCancel: pressCancel,
          onTap: () {
            ref.read(uiFeedbackProvider).tap();
            widget.onPressed();
          },
          child: SizedBox(
            width: size + 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: size,
                  height: size + 4,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 4,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            color: AppColors.cellGrey,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      AnimatedBuilder(
                        animation: pressAnimation,
                        builder: (context, child) => Transform.translate(
                          offset: Offset(0, sinkOffset),
                          child: Transform.scale(
                            scale: pressScale,
                            child: child,
                          ),
                        ),
                        child: Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            gradient: AppGradients.lightFace,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.white,
                              width: 3,
                            ),
                            boxShadow: AppShadows.soft,
                          ),
                          child: Center(
                            child: AppIcon(
                              widget.icon,
                              size: size * 0.44,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ),
                      if (widget.showDot)
                        Positioned(
                          right: 2,
                          top: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AppColors.red,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.white,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(color: AppColors.navy),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
