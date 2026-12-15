import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_radii.dart';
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

  final List<_ToastRequest> _pending = [];
  bool _busy = false;

  Future<void> enqueue(
    OverlayState overlay, {
    required String message,
    required GameToastTone tone,
    required AppIconType? icon,
  }) {
    final completer = Completer<void>();
    _pending.add(_ToastRequest(overlay, message, tone, icon, completer));
    _showNext();
    return completer.future;
  }

  void _showNext() {
    if (_busy || _pending.isEmpty) return;
    final request = _pending.removeAt(0);
    if (!request.overlay.mounted) {
      if (!request.completer.isCompleted) request.completer.complete();
      _showNext();
      return;
    }
    _busy = true;
    late final OverlayEntry entry;
    var removed = false;
    void finish() {
      if (removed) return;
      removed = true;
      entry.remove();
      if (!request.completer.isCompleted) request.completer.complete();
      _busy = false;
      _showNext();
    }

    entry = OverlayEntry(
      builder: (context) => _ToastBubble(
        message: request.message,
        tone: request.tone,
        icon: request.icon,
        onDismissed: finish,
      ),
    );
    request.overlay.insert(entry);
  }
}

class _ToastRequest {
  const _ToastRequest(
    this.overlay,
    this.message,
    this.tone,
    this.icon,
    this.completer,
  );

  final OverlayState overlay;
  final String message;
  final GameToastTone tone;
  final AppIconType? icon;
  final Completer<void> completer;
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

  bool _finished = false;

  Future<void> _run() async {
    await _controller.forward();
    await Future<void>.delayed(AppDurations.toastVisible);
    if (!mounted) {
      _finish();
      return;
    }
    await _controller.reverse();
    _finish();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onDismissed();
  }

  @override
  void dispose() {
    _finish();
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
                  color: _face,
                  borderRadius: AppRadii.pillAll,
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
