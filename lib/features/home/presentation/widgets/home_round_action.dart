import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/feedback/ui_feedback_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/pressable.dart';
import '../../../../shared_widgets/icons/app_icon.dart';

/// Round secondary action on the home screen: flat circle, icon, label under
/// it and an optional red dot for something claimable.
class HomeRoundAction extends ConsumerStatefulWidget {
  const HomeRoundAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.showDot = false,
    this.size = 62,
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
    with SingleTickerProviderStateMixin, PressableScale<HomeRoundAction> {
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
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
            child: SizedBox(
              width: size + 12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: size,
                    height: size,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AnimatedBuilder(
                          animation: pressAnimation,
                          builder: (context, child) => Transform.scale(
                            scale: pressScale,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: pressProgress == 0
                                    ? AppColors.cream
                                    : Color.lerp(
                                        AppColors.cream,
                                        AppColors.navy,
                                        0.12,
                                      )!,
                                shape: BoxShape.circle,
                              ),
                              child: child,
                            ),
                          ),
                          child: SizedBox(
                            width: size,
                            height: size,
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
                              decoration: const BoxDecoration(
                                color: AppColors.red,
                                shape: BoxShape.circle,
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
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
