import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../icons/app_icon.dart';

enum GameToastTone { info, success, error, reward }

/// Small pill banner that drops from the top and dismisses itself.
/// Toasts are queued so they never overlap.
Future<void> showGameToast(
  BuildContext context,
  String message, {
  GameToastTone tone = GameToastTone.info,
  AppIconType? icon,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return Future<void>.value();
  return GameToastQueue.instance.enqueue(
    overlay,
    message: message,
    tone: tone,
    icon: icon,
  );
}

/// Serialises toast presentation: the next toast waits for the previous one.
class GameToastQueue {
  GameToastQueue._();

  static final GameToastQueue instance = GameToastQueue._();

  Future<void> _tail = Future<void>.value();

  Future<void> enqueue(
    OverlayState overlay, {
    required String message,
    GameToastTone tone = GameToastTone.info,
    AppIconType? icon,
  }) {
    final next = _tail.then<void>(
      (_) => _present(overlay, message: message, tone: tone, icon: icon),
    );
    _tail = next;
    return next;
  }

  Future<void> _present(
    OverlayState overlay, {
    required String message,
    required GameToastTone tone,
    AppIconType? icon,
  }) {
    final completer = Completer<void>();
    late final OverlayEntry entry;
    var removed = false;

    entry = OverlayEntry(
      builder: (context) => _ToastBubble(
        message: message,
        tone: tone,
        icon: icon,
        onDismissed: () {
          if (removed) return;
          removed = true;
          entry.remove();
          if (!completer.isCompleted) completer.complete();
        },
      ),
    );

    overlay.insert(entry);
    return completer.future;
  }
}

class _ToastBubble extends StatefulWidget {
  const _ToastBubble({
    required this.message,
    required this.tone,
    required this.icon,
    required this.onDismissed,
  });

  final String message;
  final GameToastTone tone;
  final AppIconType? icon;
  final VoidCallback onDismissed;

  @override
  State<_ToastBubble> createState() => _ToastBubbleState();
}

class _ToastBubbleState extends State<_ToastBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.toast,
  );

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    await _controller.forward();
    await Future<void>.delayed(AppDurations.toastVisible);
    if (!mounted) {
      widget.onDismissed();
      return;
    }
    await _controller.reverse();
    widget.onDismissed();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _face => switch (widget.tone) {
        GameToastTone.info => AppColors.navy,
        GameToastTone.success => AppColors.green,
        GameToastTone.error => AppColors.red,
        GameToastTone.reward => AppColors.gold,
      };

  @override
  Widget build(BuildContext context) {
    final slide = Tween<Offset>(begin: const Offset(0, -1.4), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: AppCurves.bounce));

    return Positioned(
      top: MediaQuery.paddingOf(context).top + AppSpacing.sm,
      left: AppSpacing.lg,
      right: AppSpacing.lg,
      child: IgnorePointer(
        child: SlideTransition(
          position: slide,
          child: FadeTransition(
            opacity: _controller,
            child: Semantics(
              liveRegion: true,
              label: widget.message,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.alphaBlend(AppColors.white.withValues(alpha: 0.18), _face),
                      _face,
                    ],
                  ),
                  borderRadius: AppRadii.pillAll,
                  border: Border.all(color: AppColors.white, width: 2),
                  boxShadow: AppShadows.soft,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      AppIcon(
                        widget.icon!,
                        size: 20,
                        color: widget.tone == GameToastTone.reward
                            ? AppColors.navy
                            : AppColors.textLight,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Flexible(
                      child: Text(
                        widget.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.pillLabel.copyWith(
                          color: widget.tone == GameToastTone.reward
                              ? AppColors.navy
                              : AppColors.textLight,
                        ),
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
