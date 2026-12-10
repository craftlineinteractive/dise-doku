import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/routing/app_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/controls/game_switch.dart';
import '../../../../shared_widgets/dialogs/confirm_dialog.dart';
import '../../../../shared_widgets/dialogs/info_dialog.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/layout/page_header.dart';
import '../../../../shared_widgets/motion/staggered_entrance.dart';
import '../../../../shared_widgets/panels/game_panel.dart';
import '../../../home/data/mock/player_mock.dart';
import '../../data/mock/settings_mock.dart';
import '../widgets/settings_row.dart';

/// Settings: audio toggles, legal links, credits and reset.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsMockProvider);
    final controller = ref.read(settingsMockProvider.notifier);
    final animate = !settings.reduceMotion;

    return GameScaffold(
      topBar: PageHeader(
        title: 'Settings',
        onBack: () => context.backOrHome(),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xl),
        children: [
          StaggeredEntrance(
            animate: animate,
            child: GamePanel(
              child: Column(
                children: [
                  SettingsRow(
                    icon: settings.music
                        ? AppIconType.musicOn
                        : AppIconType.musicOff,
                    label: 'Music',
                    trailing: GameSwitch(
                      value: settings.music,
                      label: 'Music',
                      onChanged: controller.setMusic,
                    ),
                  ),
                  SettingsRow(
                    icon: settings.sfx
                        ? AppIconType.soundOn
                        : AppIconType.soundOff,
                    label: 'Sound effects',
                    trailing: GameSwitch(
                      value: settings.sfx,
                      label: 'Sound effects',
                      onChanged: controller.setSfx,
                    ),
                  ),
                  SettingsRow(
                    icon: AppIconType.vibration,
                    label: 'Haptics',
                    subtitle: 'Vibrate on taps and matches',
                    trailing: GameSwitch(
                      value: settings.haptics,
                      label: 'Haptics',
                      onChanged: controller.setHaptics,
                    ),
                  ),
                  SettingsRow(
                    icon: AppIconType.eye,
                    label: 'Reduce motion',
                    subtitle: 'Skip page entrance animations',
                    trailing: GameSwitch(
                      value: settings.reduceMotion,
                      label: 'Reduce motion',
                      onChanged: controller.setReduceMotion,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          StaggeredEntrance(
            index: 1,
            animate: animate,
            child: GamePanel(
              child: Column(
                children: [
                  SettingsRow(
                    icon: AppIconType.trophy,
                    label: 'Credits',
                    onTap: () => context.goCredits(),
                  ),
                  SettingsRow(
                    icon: AppIconType.shop,
                    label: 'Restore purchases',
                    onTap: () => showGameToast(
                      context,
                      'Store not connected yet',
                    ),
                  ),
                  SettingsRow(
                    icon: AppIconType.info,
                    label: 'Privacy policy',
                    onTap: () => InfoDialog.show(
                      context,
                      title: 'Privacy',
                      message:
                          'Mock policy text. The real policy page is added in '
                          'a later step.',
                    ),
                  ),
                  SettingsRow(
                    icon: AppIconType.info,
                    label: 'Terms of service',
                    onTap: () => InfoDialog.show(
                      context,
                      title: 'Terms',
                      message:
                          'Mock terms text. The real terms page is added in a '
                          'later step.',
                    ),
                  ),
                  SettingsRow(
                    icon: AppIconType.coinOrStar,
                    label: 'Rate the game',
                    onTap: () => showGameToast(
                      context,
                      'Store rating is not connected yet',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          StaggeredEntrance(
            index: 2,
            animate: animate,
            child: GameButton(
              label: 'Reset progress',
              variant: GameButtonVariant.danger,
              expand: true,
              onPressed: () => ConfirmDialog.show(
                context,
                title: 'Reset progress?',
                message: 'Mock reset. All mock coins, hearts and stars return '
                    'to the starting values.',
                confirmLabel: 'Reset',
                confirmVariant: GameButtonVariant.danger,
                onConfirm: () {
                  ref.read(playerMockProvider.notifier).reset();
                  showGameToast(
                    context,
                    'Mock progress reset',
                    tone: GameToastTone.info,
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Version label lives only here, just above the banner slot.
          Text(
            'DiceDoku v1.0.0 (mock)',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.navy.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}
