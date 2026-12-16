import 'package:disedoku/core/constants/app_assets.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('has exactly the seven roles', () {
    expect(LottieRole.values.map((r) => r.label).toList(), [
      'confetti_burst',
      'sparkles',
      'chest_open',
      'coins_burst',
      'heart_break',
      'heart_refill',
      'tutorial_hand',
    ]);
  });

  test('every role maps to a unique AppAssets.lottie path', () {
    final paths = <String>{};
    for (final role in LottieRole.values) {
      expect(role.assetPath, startsWith('assets/lottie/'));
      expect(role.assetPath, endsWith('/${role.label}.json'));
      expect(paths.add(role.assetPath), isTrue, reason: 'duplicate path');
      expect(role.fileName, '${role.label}.json');
    }
    expect(paths, AppAssets.lottie.all.toSet());
    expect(AppAssets.lottie.all, hasLength(LottieRole.values.length));
  });

  test('mode, cap and optional flag match the table', () {
    const once = {
      LottieRole.confettiBurst: 3000,
      LottieRole.chestOpen: 2500,
      LottieRole.coinsBurst: 2200,
      LottieRole.heartBreak: 1500,
      LottieRole.heartRefill: 1200,
    };
    for (final role in LottieRole.values) {
      if (once.containsKey(role)) {
        expect(role.mode, LottiePlayMode.once);
        expect(role.maxDurationMs, once[role]);
        expect(role.isLoop, isFalse);
      } else {
        expect(role.mode, LottiePlayMode.loop);
        expect(role.maxDurationMs, isNull);
        expect(role.isLoop, isTrue);
      }
      expect(role.isOptional, isTrue);
    }
    expect(LottieRole.sparkles.isLoop, isTrue);
    expect(LottieRole.tutorialHand.isLoop, isTrue);
  });

  test('forFileName resolves known names and rejects unknown ones', () {
    for (final role in LottieRole.values) {
      expect(LottieRole.forFileName(role.fileName), role);
      expect(LottieRole.forFileName('assets/lottie/${role.fileName}'), role);
    }
    expect(LottieRole.forFileName('dice_idle.json'), isNull);
  });
}
