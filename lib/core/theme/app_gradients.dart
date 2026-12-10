import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// The only gradient left in the app: the soft sky behind every screen.
/// Components are flat solid fills.
abstract final class AppGradients {
  static const LinearGradient sky = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.skyTop, AppColors.skyMid, AppColors.skyBottom],
    stops: [0.0, 0.55, 1.0],
  );
}
