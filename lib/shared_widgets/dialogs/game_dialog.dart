import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../features/settings/application/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/locale_override.dart';
import '../buttons/icon_game_button.dart';
import '../icons/app_icon.dart';

/// The one dialog shell: flat cream panel, plain bold title, small flat close
/// button, content slot and an actions row. Pops in with an overshoot.
class GameDialog extends StatelessWidget {
  const GameDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.onClose,
    this.maxWidth = 420,
    this.showCloseButton = true,
  });

  final String title;
  final Widget child;
  final Widget? actions;
  final VoidCallback? onClose;
  final double maxWidth;
  final bool showCloseButton;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle(
      style: AppTextStyles.body,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: AppRadii.dialogAll,
            boxShadow: AppShadows.overlay,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                    ),
                    if (showCloseButton) ...[
                      const SizedBox(width: AppSpacing.sm),
                      IconGameButton(
                        icon: AppIconType.close,
                        size: 40,
                        tooltip: context.l10n.closeDialog,
                        onPressed:
                            onClose ?? () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                child,
                if (actions != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  actions!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [GameDialog] with the plain dim barrier, pop-in and feedback calls.
Future<T?> showGameDialog<T>(
  BuildContext context, {
  required String title,
  required Widget child,
  Widget? actions,
  bool dismissible = true,
  double maxWidth = 420,
  bool showCloseButton = true,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final feedback = container.read(uiFeedbackProvider);
  final reduceMotion = container.read(settingsProvider).reduceMotion;
  feedback.dialogOpen();

  final result = await showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierLabel: title,
    barrierColor: AppColors.transparent,
    transitionDuration: reduceMotion ? Duration.zero : AppDurations.dialog,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return _DialogSurface(
        dismissible: dismissible,
        onDismiss: () => Navigator.of(dialogContext).pop(),
        child: GameDialog(
          title: title,
          maxWidth: maxWidth,
          showCloseButton: showCloseButton,
          onClose: () => Navigator.of(dialogContext).pop(),
          actions: actions,
          child: child,
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      if (reduceMotion) return child;
      final curved = CurvedAnimation(parent: animation, curve: AppCurves.pop);
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.86, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );

  feedback.dialogClose();
  return result;
}

class _DialogSurface extends StatelessWidget {
  const _DialogSurface({
    required this.dismissible,
    required this.onDismiss,
    required this.child,
  });

  final bool dismissible;
  final VoidCallback onDismiss;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: dismissible,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: dismissible ? onDismiss : null,
            child: const ColoredBox(color: AppColors.barrier),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.xl,
                ),
                child: SingleChildScrollView(child: child),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
