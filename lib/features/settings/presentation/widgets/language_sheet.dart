import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/language_catalog.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/panels/game_bottom_sheet.dart';

/// The language picker: one row per shipped language, plus the option to
/// follow the phone language again.
///
/// The choice lives in memory for this app run. Saving it to the device needs
/// a storage package the project does not have yet, so it is left out on
/// purpose.
Future<void> showLanguageSheet(BuildContext context) {
  return showGameBottomSheet<void>(
    context,
    title: context.l10n.settingsLanguageTitle,
    child: const _LanguageList(),
  );
}

class _LanguageList extends ConsumerWidget {
  const _LanguageList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeOverrideProvider);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.6;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        children: [
          _LanguageTile(
            title: context.l10n.settingsLanguageSystem,
            subtitle: null,
            selected: current == null,
            onTap: () => _pick(context, ref, null),
          ),
          // Only a language that really has a translation file is offered.
          for (final language in appLanguages)
            if (AppLocalizations.supportedLocales.contains(language.locale))
              _LanguageTile(
                title: language.nativeName,
                subtitle: language.englishName,
                selected: current == language.locale,
                rtl: language.isRtl,
                onTap: () => _pick(context, ref, language.locale),
              ),
        ],
      ),
    );
  }

  void _pick(BuildContext context, WidgetRef ref, Locale? locale) {
    ref.read(localeOverrideProvider.notifier).set(locale);
    Navigator.of(context).pop();
    showGameToast(
      context,
      context.l10n.settingsLanguageChanged,
      tone: GameToastTone.success,
    );
  }
}

/// One row of the picker. The native name is the title, so a player who cannot
/// read the current language still finds their own.
class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.rtl = false,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool rtl;

  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Directionality(
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.navy.withValues(alpha: 0.55),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (selected)
              const AppIcon(AppIconType.check, size: 20, color: AppColors.green),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: subtitle == null ? title : '$title, $subtitle',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(child: row),
      ),
    );
  }
}
