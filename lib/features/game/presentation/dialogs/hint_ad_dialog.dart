import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/audio_config.dart';
import '../../../../core/audio/audio_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../../shared_widgets/icons/app_icon.dart';

/// Offers one more hint for a rewarded ad, after the free hint is spent.
///
/// [onWatchAd] runs when the player accepts. The ad layer is still a mock, so
/// the caller applies the hint at once and says that the ad is not connected.
Future<void> showHintAdDialog(
  BuildContext context, {
  required VoidCallback onWatchAd,
}) {
  return showGameDialog<void>(
    context,
    title: context.l10n.hintFreeUsedTitle,
    child: Builder(
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        void close() => Navigator.of(dialogContext).pop();

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.hintFreeUsedBody,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.35,
                color: Color(0xFF161D33),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            GameButton(
              label: l10n.commonWatchAd,
              icon: AppIconType.play,
              variant: GameButtonVariant.gold,
              expand: true,
              semanticLabel: l10n.commonWatchAd,
              onPressed: () async {
                final audio = ProviderScope.containerOf(
                  dialogContext,
                  listen: false,
                ).read(audioServiceProvider);
                close();
                // The debug fake ad stands in for a rewarded ad: audio stays
                // suspended for its short run, then the reward is handed over.
                await audio.runSuspended(() async {
                  await Future<void>.delayed(AudioConfig.debugAdDuration);
                  onWatchAd();
                });
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            GameButton(
              label: l10n.commonNotNow,
              variant: GameButtonVariant.secondary,
              expand: true,
              onPressed: close,
            ),
          ],
        );
      },
    ),
  );
}
