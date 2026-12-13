import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/locale_override.dart';
import '../buttons/game_button.dart';
import 'game_dialog.dart';

/// Title + message + confirm/cancel. Layout only; the caller decides actions.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onConfirm,
    this.onCancel,
    this.confirmLabel,
    this.cancelLabel,
    this.confirmVariant = GameButtonVariant.primary,
  });

  final String title;
  final String message;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final String? confirmLabel;
  final String? cancelLabel;
  final GameButtonVariant confirmVariant;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    required VoidCallback onConfirm,
    String? confirmLabel,
    String? cancelLabel,
    bool dismissible = true,
    GameButtonVariant confirmVariant = GameButtonVariant.primary,
  }) {
    return showGameDialog<void>(
      context,
      title: title,
      dismissible: dismissible,
      child: Builder(
        builder: (dialogContext) => ConfirmDialog(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
          confirmVariant: confirmVariant,
          onConfirm: () {
            Navigator.of(dialogContext).pop();
            onConfirm();
          },
          onCancel: () => Navigator.of(dialogContext).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: AppColors.textDark),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: GameButton(
                label: cancelLabel ?? context.l10n.commonCancel,
                variant: GameButtonVariant.ghost,
                expand: true,
                onPressed: onCancel ?? () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: GameButton(
                label: confirmLabel ?? context.l10n.commonYes,
                variant: confirmVariant,
                expand: true,
                onPressed: onConfirm,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
