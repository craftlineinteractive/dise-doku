import 'package:flutter/material.dart'
    show DropdownButton, DropdownMenuItem, Material, MaterialType;
import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../shared_widgets/buttons/game_button.dart';
import '../../../shared_widgets/controls/game_slider.dart';
import '../../../shared_widgets/panels/game_panel.dart';

/// Dev-only control strip for the game preview: board picker, device size and
/// text scale. Kept plainly readable on purpose; it is not game art.
class PreviewControls extends StatelessWidget {
  const PreviewControls({
    super.key,
    required this.boardNames,
    required this.selectedBoard,
    required this.onBoardSelected,
    required this.deviceSizes,
    required this.selectedSize,
    required this.onSizeSelected,
    required this.textScale,
    required this.onTextScaleChanged,
  });

  final List<String> boardNames;
  final int selectedBoard;
  final ValueChanged<int> onBoardSelected;
  final List<Size> deviceSizes;
  final int selectedSize;
  final ValueChanged<int> onSizeSelected;
  final double textScale;
  final ValueChanged<double> onTextScaleChanged;

  static const List<Size> sizes = [
    Size(360, 640),
    Size(390, 844),
    Size(430, 932),
  ];

  String _sizeLabel(Size size) =>
      '${size.width.toInt()}x${size.height.toInt()}';

  @override
  Widget build(BuildContext context) {
    return GamePanel(
      variant: GamePanelVariant.dark,
      radius: AppRadii.panel,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: _BoardPicker(
                  names: boardNames,
                  selected: selectedBoard,
                  onSelected: onBoardSelected,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${textScale.toStringAsFixed(1)}x',
                style: AppTextStyles.numberSmall.copyWith(
                  color: AppColors.textLight,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (var i = 0; i < deviceSizes.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: GameButton(
                    label: _sizeLabel(deviceSizes[i]),
                    size: GameButtonSize.small,
                    variant: i == selectedSize
                        ? GameButtonVariant.primary
                        : GameButtonVariant.ghost,
                    onPressed: () => onSizeSelected(i),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          GameSlider(
            value: textScale,
            min: 1.0,
            max: 1.5,
            semanticLabel: 'Preview text scale',
            onChanged: onTextScaleChanged,
          ),
        ],
      ),
    );
  }
}

class _BoardPicker extends StatelessWidget {
  const _BoardPicker({
    required this.names,
    required this.selected,
    required this.onSelected,
  });

  final List<String> names;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.minTouchTarget,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.navyLight, AppColors.navy],
        ),
        borderRadius: AppRadii.pillAll,
        border: Border.all(color: AppColors.white, width: 2),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: DropdownButton<int>(
          value: selected,
          isExpanded: true,
          isDense: true,
          underline: const SizedBox.shrink(),
          iconEnabledColor: AppColors.textLight,
          dropdownColor: AppColors.navy,
          borderRadius: AppRadii.panelAll,
          style: AppTextStyles.body.copyWith(color: AppColors.textLight),
          items: [
            for (var i = 0; i < names.length; i++)
              DropdownMenuItem<int>(
                value: i,
                child: Text(
                  names[i],
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textLight,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
          onChanged: (value) {
            if (value != null) onSelected(value);
          },
        ),
      ),
    );
  }
}
