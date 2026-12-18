import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared_widgets/buttons/game_button.dart';
import '../../shared_widgets/buttons/icon_game_button.dart';
import '../../shared_widgets/controls/game_slider.dart';
import '../../shared_widgets/feedback/game_toast.dart';
import '../../shared_widgets/icons/app_icon.dart';
import '../../shared_widgets/layout/game_scaffold.dart';
import '../../shared_widgets/layout/game_top_bar.dart';
import 'gallery_section.dart';
import 'sections/buttons_section.dart';
import 'sections/controls_section.dart';
import 'sections/game_visuals_section.dart';
import 'sections/icons_section.dart';
import 'sections/indicators_section.dart';
import 'sections/overlays_section.dart';
import 'sections/panels_section.dart';

/// Debug-only gallery of every widget, variant and state in the UI kit.
class DevGalleryScreen extends StatefulWidget {
  const DevGalleryScreen({super.key});

  @override
  State<DevGalleryScreen> createState() => _DevGalleryScreenState();
}

class _DevGalleryScreenState extends State<DevGalleryScreen> {
  double _textScale = 1.0;

  void _announce(String message) {
    showGameToast(
      context,
      message,
      tone: GameToastTone.success,
      icon: AppIconType.check,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(_textScale),
      ),
      child: GameScaffold(
        topBar: GameTopBar(
          title: 'DiceDoku UI Kit',
          leading: [
            IconGameButton(
              icon: AppIconType.home,
              tooltip: 'Home',
              onPressed: () => _announce('Home tapped'),
            ),
          ],
          trailing: [
            IconGameButton(
              icon: AppIconType.settings,
              tooltip: 'Settings',
              onPressed: () => _announce('Settings tapped'),
            ),
          ],
        ),
        body: RepaintBoundary(
          child: ListView(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            children: [
              GallerySection(
                title: 'Text scale',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: GameSlider(
                          value: _textScale,
                          min: 1.0,
                          max: 1.5,
                          semanticLabel: 'Text scale',
                          onChanged: (v) => setState(() => _textScale = v),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        '${_textScale.toStringAsFixed(1)}x',
                        style: AppTextStyles.numberSmall
                            .copyWith(color: AppColors.navy),
                      ),
                    ],
                  ),
                  const GalleryLabel(
                    'Check every section for overflow at 1.5x.',
                  ),
                ],
              ),
              ButtonsSection(onTapDemo: _announce),
              PanelsSection(),
              IndicatorsSection(),
              ControlsSection(),
              OverlaysSection(),
              IconsSection(),
              const GameVisualsSection(),
              GallerySection(
                title: 'Dev labs',
                children: [
                  GameButton(
                    label: 'Sound lab',
                    size: GameButtonSize.small,
                    expand: true,
                    onPressed: () => context.push(AppRoutes.soundLabPath),
                  ),
                  GameButton(
                    label: 'Lottie lab',
                    size: GameButtonSize.small,
                    expand: true,
                    variant: GameButtonVariant.secondary,
                    onPressed: () => context.push(AppRoutes.lottieLabPath),
                  ),
                  GameButton(
                    label: 'Purchase lab',
                    size: GameButtonSize.small,
                    expand: true,
                    variant: GameButtonVariant.secondary,
                    onPressed: () => context.push(AppRoutes.purchaseLabPath),
                  ),
                  GameButton(
                    label: 'Map lab',
                    size: GameButtonSize.small,
                    expand: true,
                    variant: GameButtonVariant.secondary,
                    onPressed: () => context.push(AppRoutes.mapLabPath),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
