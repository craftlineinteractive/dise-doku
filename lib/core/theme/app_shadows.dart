import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// One shadow token, used only for floating layers: dialogs, bottom sheets
/// and the die being dragged. Components never cast a shadow.
abstract final class AppShadows {
  /// Very soft drop shadow for a floating layer.
  static const List<BoxShadow> overlay = [
    BoxShadow(
      color: AppColors.shadowSoft,
      blurRadius: 24,
      offset: Offset(0, 10),
    ),
  ];

  /// Slightly stronger lift for the die held under the finger.
  static const List<BoxShadow> drag = [
    BoxShadow(
      color: AppColors.shadowSoft,
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];

  /// Short, firm shadow under a die the player picked up.
  static const List<BoxShadow> lifted = [
    BoxShadow(
      color: AppColors.shadowHard,
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];

  /// The contact shadow that makes a die sit above a sunken cell.
  static const List<BoxShadow> die = [
    BoxShadow(
      color: AppColors.shadowHard,
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];
}
