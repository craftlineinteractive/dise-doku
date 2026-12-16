import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:disedoku/features/settings/domain/settings_state.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_cache.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Container with a test cache, optional forced fallback and reduce motion.
ProviderContainer makeLottieContainer({
  required LottieCache cache,
  bool forceFallback = false,
  bool reduceMotion = false,
}) {
  return ProviderContainer(
    overrides: [
      lottieCacheProvider.overrideWithValue(cache),
      forceLottieFallbackProvider.overrideWithValue(forceFallback),
      initialSettingsProvider.overrideWithValue(
        SettingsState(reduceMotion: reduceMotion),
      ),
    ],
  );
}

/// App shell with the minimal ambient widgets [GameLottie] needs.
Widget lottieApp(ProviderContainer container, Widget child) {
  return UncontrolledProviderScope(
    container: container,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(360, 640)),
        child: child,
      ),
    ),
  );
}

/// A visible static fallback marker with a known key.
Widget fallbackBox({Key? key = const ValueKey('fallback')}) => SizedBox(
      key: key,
      width: 80,
      height: 80,
      child: const ColoredBox(color: Color(0xFFFFCC00)),
    );
