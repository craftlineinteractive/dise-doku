import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../typography/outlined_text.dart';
import '../../core/theme/app_text_styles.dart';

/// Bottom sheet with the same visual language as the dialogs: cream panel,
/// drawn drag handle, bounce entry and a dimmed blurred barrier.
class GameBottomSheet extends StatelessWidget {
  const GameBottomSheet({
    super.key,
    this.title,
    required this.child,
    this.dragHandleKey = const ValueKey('sheet-drag-handle'),
  });

  final String? title;
  final Widget child;
  final Key dragHandleKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.white, AppColors.cream],
        ),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.dialog),
        ),
        border: Border(
          top: BorderSide(color: AppColors.white, width: 3),
        ),
        boxShadow: [
          BoxShadow(color: AppColors.shadowStrong, blurRadius: 30),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              key: dragHandleKey,
              width: 52,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.cellGrey,
                borderRadius: AppRadii.pillAll,
              ),
            ),
            if (title != null) ...[
              const SizedBox(height: AppSpacing.lg),
              OutlinedText(
                title!,
                style: AppTextStyles.title.copyWith(color: AppColors.textLight),
                strokeWidth: 3,
                maxLines: 1,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            child,
          ],
        ),
      ),
    );
  }
}

/// Slides a [GameBottomSheet] up with a bounce; drag down or tap the barrier
/// to dismiss.
Future<T?> showGameBottomSheet<T>(
  BuildContext context, {
  String? title,
  required Widget child,
  bool dismissible = true,
}) async {
  final feedback =
      ProviderScope.containerOf(context, listen: false).read(uiFeedbackProvider);
  feedback.dialogOpen();

  final result = await showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierLabel: title ?? 'Sheet',
    barrierColor: AppColors.transparent,
    transitionDuration: AppDurations.sheet,
    pageBuilder: (sheetContext, animation, secondaryAnimation) {
      void dismiss() => Navigator.of(sheetContext).pop();
      return Stack(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: dismissible ? dismiss : null,
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: const ColoredBox(color: AppColors.barrier),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onVerticalDragEnd: dismissible
                  ? (details) {
                      if ((details.primaryVelocity ?? 0) > 200) dismiss();
                    }
                  : null,
              child: GameBottomSheet(title: title, child: child),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, page) {
      final curved = CurvedAnimation(parent: animation, curve: AppCurves.bounce);
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: page,
        ),
      );
    },
  );

  feedback.dialogClose();
  return result;
}
