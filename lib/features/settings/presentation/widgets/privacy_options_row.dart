import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ads/ads_gate.dart';
import '../../../../core/ads/ads_providers.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import 'settings_row.dart';

/// Shown only when UMP says a privacy options entry point is required.
class PrivacyOptionsRow extends ConsumerWidget {
  const PrivacyOptionsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final required = ref.watch(
      adsRuntimeProvider.select(
        (state) => state.consent.privacyOptionsRequired,
      ),
    );
    if (!required) return const SizedBox.shrink();
    return SettingsRow(
      icon: AppIconType.info,
      label: context.l10n.settingsPrivacyOptions,
      onTap: () => ref.read(consentServiceProvider).showPrivacyOptions(),
    );
  }
}
