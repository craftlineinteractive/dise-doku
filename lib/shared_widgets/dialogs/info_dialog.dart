import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../buttons/game_button.dart';
import '../icons/app_icon.dart';
import 'game_dialog.dart';

/// Informational dialog: icon, message and a single "Got it" action.
class InfoDialog extends StatelessWidget {
  const InfoDialog({
    super.key,
    required this.title,
    required this.message,
    this.icon = AppIconType.info,
    this.actionLabel = 'Got it',
    this.onClose,
  });

  final String title;
  final String message;
  final AppIconType icon;
  final String actionLabel;
  final VoidCallback? onClose;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    AppIconType icon = AppIconType.info,
    String actionLabel = 'Got it',
  }) {
    return showGameDialog<void>(
      context,
      title: title,
      child: InfoDialog(
        title: title,
        message: message,
        icon: icon,
        actionLabel: actionLabel,
        onClose: () => Navigator.of(context).maybePop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(icon, size: 44, color: AppColors.blue),
        const SizedBox(height: AppSpacing.md),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
        const SizedBox(height: AppSpacing.xl),
        GameButton(
          label: actionLabel,
          expand: true,
          onPressed: onClose ?? () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}
