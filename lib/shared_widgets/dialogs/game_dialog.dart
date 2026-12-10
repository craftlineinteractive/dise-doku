import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../buttons/icon_game_button.dart';
import '../icons/app_icon.dart';
import '../panels/game_panel.dart';
import '../panels/ribbon_header.dart';

/// The one dialog shell: dimmed blurred barrier, ribbon tab, corner close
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
    this.ribbonColor = AppColors.blue,
  });

  final String title;
  final Widget child;
  final Widget? actions;
  final VoidCallback? onClose;
  final double maxWidth;
  final bool showCloseButton;
  final Color ribbonColor;

  @override
  Widget build(BuildContext context) {
    // The ribbon and the close button sit outside the panel, so they need the
    // game text style too; MaterialApp's default is an error style.
    return DefaultTextStyle(
      style: AppTextStyles.body,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
          GamePanel(
            radius: AppRadii.dialog,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xxl + AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                child,
                if (actions != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  actions!,
                ],
              ],
            ),
          ),
          Positioned(
            top: -AppSpacing.lg,
            left: AppSpacing.xl,
            right: AppSpacing.xl,
            child: Center(
              child: SizedBox(
                width: 200,
                child: RibbonHeader(title: title, color: ribbonColor),
              ),
            ),
          ),
            if (showCloseButton)
              Positioned(
                top: -AppSpacing.md,
                right: -AppSpacing.sm,
                child: IconGameButton(
                  icon: AppIconType.close,
                  size: 44,
                  tooltip: 'Close dialog',
                  onPressed: onClose ?? () => Navigator.of(context).maybePop(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shows [GameDialog] with the standard barrier, animation and feedback calls.
Future<T?> showGameDialog<T>(
  BuildContext context, {
  required String title,
  required Widget child,
  Widget? actions,
  bool dismissible = true,
  double maxWidth = 420,
  bool showCloseButton = true,
  Color ribbonColor = AppColors.blue,
}) async {
  final feedback =
      ProviderScope.containerOf(context, listen: false).read(uiFeedbackProvider);
  feedback.dialogOpen();

  final result = await showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierLabel: title,
    barrierColor: AppColors.transparent,
    transitionDuration: AppDurations.dialog,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return _DialogSurface(
        dismissible: dismissible,
        onDismiss: () => Navigator.of(dialogContext).pop(),
        child: GameDialog(
          title: title,
          maxWidth: maxWidth,
          showCloseButton: showCloseButton,
          ribbonColor: ribbonColor,
          onClose: () => Navigator.of(dialogContext).pop(),
          actions: actions,
          child: child,
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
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
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: const ColoredBox(color: AppColors.barrier),
            ),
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
