import 'package:disedoku/shared_widgets/lottie/lottie_policy.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_role.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('planLottie', () {
    LottieRole role(LottiePlayMode mode) => mode == LottiePlayMode.once
        ? LottieRole.confettiBurst
        : LottieRole.sparkles;

    test('no composition falls back', () {
      expect(
        planLottie(
          role: LottieRole.confettiBurst,
          hasComposition: false,
          forceFallback: false,
          reduceMotion: false,
          admitted: true,
        ),
        LottiePlan.fallback,
      );
    });

    test('force fallback wins even with a composition', () {
      expect(
        planLottie(
          role: LottieRole.confettiBurst,
          hasComposition: true,
          forceFallback: true,
          reduceMotion: false,
          admitted: true,
        ),
        LottiePlan.fallback,
      );
    });

    test('reduce motion: once role shows the final frame', () {
      expect(
        planLottie(
          role: role(LottiePlayMode.once),
          hasComposition: true,
          forceFallback: false,
          reduceMotion: true,
          admitted: true,
        ),
        LottiePlan.finalFrame,
      );
    });

    test('reduce motion: loop role shows a still frame', () {
      expect(
        planLottie(
          role: role(LottiePlayMode.loop),
          hasComposition: true,
          forceFallback: false,
          reduceMotion: true,
          admitted: true,
        ),
        LottiePlan.stillFrame,
      );
    });

    test('no slot falls back to the static final frame', () {
      for (final mode in LottiePlayMode.values) {
        expect(
          planLottie(
            role: role(mode),
            hasComposition: true,
            forceFallback: false,
            reduceMotion: false,
            admitted: false,
          ),
          LottiePlan.finalFrame,
        );
      }
    });

    test('play false shows a still frame', () {
      expect(
        planLottie(
          role: LottieRole.sparkles,
          hasComposition: true,
          forceFallback: false,
          reduceMotion: false,
          admitted: true,
          play: false,
        ),
        LottiePlan.stillFrame,
      );
    });

    test('normal request plays', () {
      expect(
        planLottie(
          role: LottieRole.confettiBurst,
          hasComposition: true,
          forceFallback: false,
          reduceMotion: false,
          admitted: true,
        ),
        LottiePlan.play,
      );
    });

    test('static frame progress', () {
      expect(staticProgressFor(LottiePlan.stillFrame), 0.0);
      expect(staticProgressFor(LottiePlan.finalFrame), 1.0);
      expect(staticProgressFor(LottiePlan.play), isNull);
      expect(staticProgressFor(LottiePlan.fallback), isNull);
    });
  });

  group('LottiePolicy counter', () {
    test('admits two, refuses the third, and reuses released slots', () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final policy = container.read(lottiePolicyProvider);
        expect(policy.activeCount, 0);

        expect(policy.acquire(), isTrue);
        expect(policy.acquire(), isTrue);
        expect(policy.activeCount, kMaxConcurrentLottie);
        expect(policy.acquire(), isFalse);
        expect(policy.activeCount, 2);

        policy.release();
        expect(policy.activeCount, 1);
        expect(policy.acquire(), isTrue);
        expect(policy.activeCount, 2);
      });

      test('release never goes below zero', () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final policy = container.read(lottiePolicyProvider)
          ..release()
          ..release();
        expect(policy.activeCount, 0);
      });

      test('reset clears the counter', () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final policy = container.read(lottiePolicyProvider)
          ..acquire()
          ..acquire()
          ..reset();
        expect(policy.activeCount, 0);
      });

      test('active count notifies listeners', () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final policy = container.read(lottiePolicyProvider);
        final seen = <int>[];
        policy.activeListenable.addListener(
          () => seen.add(policy.activeCount),
        );
        policy
          ..acquire()
          ..release();
        expect(seen, [1, 0]);
      });

      test('released after scope disposal is ignored', () {
        final container = ProviderContainer();
        final policy = container.read(lottiePolicyProvider)..acquire();
        container.dispose();
        expect(policy.release, returnsNormally);
      });
  });
}
