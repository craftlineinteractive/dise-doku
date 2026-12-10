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
}
