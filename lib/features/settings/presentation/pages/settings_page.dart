import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/purchases/purchase_providers.dart';
import '../../../../core/routing/app_navigation.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/back_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/language_catalog.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/controls/game_switch.dart';
import '../../../../shared_widgets/dialogs/confirm_dialog.dart';
import '../../../../shared_widgets/dialogs/info_dialog.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/indicators/game_loader.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/layout/page_header.dart';
import '../../../../shared_widgets/motion/staggered_entrance.dart';
import '../../../../shared_widgets/panels/game_panel.dart';
import '../../../../shared_widgets/purchases/restore_feedback.dart';
import '../../../profile/application/profile_controller.dart';
import '../../application/settings_controller.dart';
import '../widgets/language_sheet.dart';
import '../widgets/privacy_options_row.dart';
import '../widgets/settings_row.dart';

/// Settings: audio toggles, legal links, credits and reset.
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _restoring = false;

  Future<void> _restore() async {
    if (_restoring) return;
    setState(() => _restoring = true);
    final service = ref.read(purchaseServiceProvider);
    final result = await service.restore();
    if (!mounted) return;
    setState(() => _restoring = false);
    await showRestoreResultToast(
      context,
      result,
      count: service.lastRestoreCount,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final animate = !settings.reduceMotion;
    final l10n = context.l10n;
    final locale = ref.watch(localeOverrideProvider);
    // "Device language" when the player follows the phone, else the native
    // name of the picked language.
    final languageName = locale == null
        ? l10n.settingsLanguageSystem
        : (languageFor(locale)?.nativeName ?? locale.toLanguageTag());

    return BackScope(
      routeKey: AppRoutes.settingsPath,
      child: GameScaffold(
        topBar: PageHeader(
          title: l10n.settingsTitle,
          onBack: () => context.backOrHome(),
        ),
        body: ListView(
          padding: const EdgeInsets.only(
            top: AppSpacing.sm,
            bottom: AppSpacing.xl,
          ),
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
                      label: l10n.settingsMusic,
                      trailing: GameSwitch(
                        value: settings.music,
                        label: l10n.settingsMusic,
                        onChanged: controller.setMusic,
                      ),
                    ),
                    SettingsRow(
                      icon: settings.sfx
                          ? AppIconType.soundOn
                          : AppIconType.soundOff,
                      label: l10n.settingsSfx,
                      trailing: GameSwitch(
                        value: settings.sfx,
                        label: l10n.settingsSfx,
                        onChanged: controller.setSfx,
                      ),
                    ),
                    SettingsRow(
                      icon: AppIconType.vibration,
                      label: l10n.settingsHaptics,
                      subtitle: l10n.settingsHapticsSub,
                      trailing: GameSwitch(
                        value: settings.haptics,
                        label: l10n.settingsHaptics,
                        onChanged: controller.setHaptics,
                      ),
                    ),
                    SettingsRow(
                      icon: AppIconType.eye,
                      label: l10n.settingsReduceMotion,
                      subtitle: l10n.settingsReduceMotionSub,
                      trailing: GameSwitch(
                        value: settings.reduceMotion,
                        label: l10n.settingsReduceMotion,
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
                      icon: AppIconType.language,
                      label: l10n.settingsLanguage,
                      subtitle: languageName,
                      onTap: () => showLanguageSheet(context),
                    ),
                    SettingsRow(
                      icon: AppIconType.shop,
                      label: l10n.settingsRestore,
                      subtitle: _restoring ? l10n.shopRestoring : null,
                      trailing: _restoring ? const GameLoader(size: 20) : null,
                      onTap: _restoring ? null : _restore,
                    ),
                    const PrivacyOptionsRow(),
                    SettingsRow(
                      icon: AppIconType.info,
                      label: l10n.settingsPrivacy,
                      onTap: () => InfoDialog.show(
                        context,
                        title: l10n.settingsPrivacyTitle,
                        message: l10n.settingsPrivacyBody,
                      ),
                    ),
                    SettingsRow(
                      icon: AppIconType.info,
                      label: l10n.settingsTerms,
                      onTap: () => InfoDialog.show(
                        context,
                        title: l10n.settingsTermsTitle,
                        message: l10n.settingsTermsBody,
                      ),
                    ),
                    SettingsRow(
                      icon: AppIconType.coinOrStar,
                      label: l10n.settingsRate,
                      onTap: () =>
                          showGameToast(context, l10n.toastRatingNotConnected),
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
                label: l10n.settingsResetProgress,
                variant: GameButtonVariant.danger,
                expand: true,
                onPressed: () => ConfirmDialog.show(
                  context,
                  title: l10n.settingsResetTitle,
                  message: l10n.settingsResetBody,
                  confirmLabel: l10n.commonReset,
                  confirmVariant: GameButtonVariant.danger,
                  onConfirm: () {
                    ref.read(profileProvider.notifier).resetProgress();
                    showGameToast(
                      context,
                      l10n.toastProgressReset,
                      tone: GameToastTone.info,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // Version label lives only here, just above the banner slot.
            Text(
              l10n.settingsVersion,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.navy.withValues(alpha: 0.55),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
