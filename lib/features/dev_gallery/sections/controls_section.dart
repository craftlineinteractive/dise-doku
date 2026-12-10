import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared_widgets/controls/game_slider.dart';
import '../../../shared_widgets/controls/game_switch.dart';
import '../../../shared_widgets/icons/app_icon.dart';
import '../../../shared_widgets/indicators/game_loader.dart';
import '../gallery_section.dart';

class ControlsSection extends StatefulWidget {
  const ControlsSection({super.key});

  @override
  State<ControlsSection> createState() => _ControlsSectionState();
}

class _ControlsSectionState extends State<ControlsSection> {
  bool _sound = true;
  bool _music = false;
  bool _vibration = true;
  double _volume = 0.7;

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: 'Controls',
      ribbonColor: AppColors.navy,
      children: [
        _SwitchRow(
          icon: AppIconType.soundOn,
          label: 'Sound effects',
          value: _sound,
          onChanged: (v) => setState(() => _sound = v),
        ),
        _SwitchRow(
          icon: AppIconType.musicOn,
          label: 'Music',
          value: _music,
          onChanged: (v) => setState(() => _music = v),
        ),
        _SwitchRow(
          icon: AppIconType.vibration,
          label: 'Vibration',
          value: _vibration,
          onChanged: (v) => setState(() => _vibration = v),
        ),
        const GalleryLabel('Slider'),
        GameSlider(
          value: _volume,
          semanticLabel: 'Volume',
          onChanged: (v) => setState(() => _volume = v),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            const GameLoader(),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Text(
                'Bouncing dice loader — used on buttons and screens.',
                style: AppTextStyles.bodySmall,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final AppIconType icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          AppIcon(icon, size: 22, color: AppColors.navy),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(label, style: AppTextStyles.body)),
          GameSwitch(value: value, onChanged: onChanged, label: label),
        ],
      ),
    );
  }
}
