import '../../core/constants/app_assets.dart';

/// How a role plays when its file is present.
enum LottiePlayMode { once, loop }

/// The seven Lottie animation roles in DiceDoku.
///
/// Every role is optional: a missing or invalid file falls back to the
/// existing code-drawn visual. Paths live in [AppAssets.lottie].
enum LottieRole {
  confettiBurst(
    label: 'confetti_burst',
    mode: LottiePlayMode.once,
    maxDurationMs: 3000,
  ),
  sparkles(
    label: 'sparkles',
    mode: LottiePlayMode.loop,
  ),
  chestOpen(
    label: 'chest_open',
    mode: LottiePlayMode.once,
    maxDurationMs: 2500,
  ),
  coinsBurst(
    label: 'coins_burst',
    mode: LottiePlayMode.once,
    maxDurationMs: 2200,
  ),
  heartBreak(
    label: 'heart_break',
    mode: LottiePlayMode.once,
    maxDurationMs: 1500,
  ),
  heartRefill(
    label: 'heart_refill',
    mode: LottiePlayMode.once,
    maxDurationMs: 1200,
  ),
  tutorialHand(
    label: 'tutorial_hand',
    mode: LottiePlayMode.loop,
  );

  const LottieRole({
    required this.label,
    required this.mode,
    this.maxDurationMs,
    this.isOptional = true,
  });

  /// File base name without the `.json` extension.
  final String label;
  final LottiePlayMode mode;

  /// Longest play time for a once role; null for loop roles.
  final int? maxDurationMs;

  /// All roles are optional and fall back when missing.
  final bool isOptional;

  /// Asset path from [AppAssets.lottie].
  String get assetPath => switch (this) {
        LottieRole.confettiBurst => AppAssets.lottie.confettiBurst,
        LottieRole.sparkles => AppAssets.lottie.sparkles,
        LottieRole.chestOpen => AppAssets.lottie.chestOpen,
        LottieRole.coinsBurst => AppAssets.lottie.coinsBurst,
        LottieRole.heartBreak => AppAssets.lottie.heartBreak,
        LottieRole.heartRefill => AppAssets.lottie.heartRefill,
        LottieRole.tutorialHand => AppAssets.lottie.tutorialHand,
      };

  /// File name inside `assets/lottie/`, e.g. `confetti_burst.json`.
  String get fileName => '$label.json';

  bool get isLoop => mode == LottiePlayMode.loop;

  /// Cap in milliseconds; null when the role has no cap.
  int? get capMs => maxDurationMs;

  /// Finds a role by file name (or base name); null when unknown.
  static LottieRole? forFileName(String fileName) {
    final base = fileName.split('/').last.replaceAll('.json', '');
    for (final role in values) {
      if (role.label == base) return role;
    }
    return null;
  }
}
