import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/locale_override.dart';
import '../../domain/map_config.dart';
import '../../domain/section_theme.dart';

String themeName(AppLocalizations l10n, SectionTheme theme) =>
    switch (theme.nameKey) {
      'mapThemeSunnyMeadow' => l10n.mapThemeSunnyMeadow,
      'mapThemeSandyShore' => l10n.mapThemeSandyShore,
      'mapThemePineForest' => l10n.mapThemePineForest,
      'mapThemeSnowyPeaks' => l10n.mapThemeSnowyPeaks,
      'mapThemeDesertDunes' => l10n.mapThemeDesertDunes,
      'mapThemeCherryGarden' => l10n.mapThemeCherryGarden,
      'mapThemeCloudKingdom' => l10n.mapThemeCloudKingdom,
      'mapThemeCrystalCaves' => l10n.mapThemeCrystalCaves,
      'mapThemeAutumnHills' => l10n.mapThemeAutumnHills,
      'mapThemeNightSky' => l10n.mapThemeNightSky,
      _ => l10n.mapThemeSunnyMeadow,
    };

/// Dark navy pill that drops from the top for the section unlock moment.
/// [slide] is 0 hidden above the screen and 1 fully shown.
class SectionBanner extends StatelessWidget {
  const SectionBanner({
    super.key,
    required this.section,
    required this.theme,
    required this.slide,
  });

  final int section;
  final SectionTheme theme;
  final double slide;

  @override
  Widget build(BuildContext context) {
    final s = slide.clamp(0.0, 1.0);
    if (s <= 0) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Transform.translate(
      offset: Offset(0, -(1 - s) * MapConfig.bannerHeight),
      child: Opacity(
        opacity: s,
        child: Container(
          key: const ValueKey<String>('map-section-banner'),
          constraints: const BoxConstraints(
            minHeight: MapConfig.bannerHeight,
            maxWidth: 320,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: AppRadii.pillAll,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.mapSectionTitle(section),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.title.copyWith(color: AppColors.cream),
              ),
              const SizedBox(height: 2),
              Text(
                themeName(l10n, theme),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.goldLight,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
