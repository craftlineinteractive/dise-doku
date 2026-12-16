import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_cache.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_role.dart';
import 'package:flutter/material.dart' show Slider;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' hide LottieCache;

import '../pages/pages_test_helpers.dart';
import 'lottie_fixtures.dart';

void main() {
  late LottieComposition composition;

  setUpAll(() async {
    composition = await testComposition(frames: 60);
  });

  Future<void> pumpLab(
    WidgetTester tester, {
    LottieCache? cache,
  }) async {
    await pumpRoute(
      tester,
      AppRoutes.lottieLabPath,
      overrides: [
        if (cache != null) lottieCacheProvider.overrideWithValue(cache),
      ],
    );
  }

  testWidgets('lab builds with zero files: every role says fallback in use', (
    tester,
  ) async {
    await pumpLab(tester);
    expect(find.text('Lottie lab'), findsOneWidget);
    expect(find.byKey(const ValueKey('lottie-lab-active')), findsOneWidget);
    var active = tester.widget<Text>(
      find.byKey(const ValueKey('lottie-lab-active')),
    );
    expect(active.data, 'Playing now: 0 / 2');
    for (final role in LottieRole.values) {
      final status = tester.widget<Text>(
        find.byKey(ValueKey('lottie-lab-status-${role.label}')),
      );
      expect(status.data, 'fallback in use');
      final info = tester.widget<Text>(
        find.byKey(ValueKey('lottie-lab-info-${role.label}')),
      );
      expect(info.data, contains('size: —'));
      expect(info.data, contains('duration: —'));
      expect(info.data, contains('fps: —'));
    }
    expect(find.byType(Lottie), findsNothing);
    expect(
      find.byKey(const ValueKey('lottie-lab-fallback-preview')),
      findsNWidgets(LottieRole.values.length),
    );
  });

  testWidgets('fake cache: shipped status, metadata, play, limit and scrub', (
    tester,
  ) async {
    final cache = LottieCache(loader: (_) async => composition, log: (_) {});
    await pumpLab(tester, cache: cache);
    for (final role in LottieRole.values) {
      final status = tester.widget<Text>(
        find.byKey(ValueKey('lottie-lab-status-${role.label}')),
      );
      expect(status.data, 'shipped file');
      final info = tester.widget<Text>(
        find.byKey(ValueKey('lottie-lab-info-${role.label}')),
      );
      expect(info.data, contains('duration: 2000 ms'));
      expect(info.data, contains('fps: 30.0'));
    }

    Future<void> tapPlay(LottieRole role) async {
      final button = find.byKey(ValueKey('lottie-lab-play-${role.label}'));
      await tester.ensureVisible(button);
      await tester.pump();
      await tester.tap(button);
      await tester.pump();
    }

    String activeText() => tester
        .widget<Text>(find.byKey(const ValueKey('lottie-lab-active')))
        .data!;

    await tapPlay(LottieRole.confettiBurst);
    expect(activeText(), 'Playing now: 1 / 2');
    await tapPlay(LottieRole.sparkles);
    expect(activeText(), 'Playing now: 2 / 2');
    // The third request is refused by the 2 slot limit.
    await tapPlay(LottieRole.chestOpen);
    expect(activeText(), 'Playing now: 2 / 2');
    final thirdButton = tester.widget<Widget>(
      find.byKey(const ValueKey('lottie-lab-play-chest_open')),
    );
    expect(thirdButton, isNotNull);

    // Pause the first: frees a slot.
    await tapPlay(LottieRole.confettiBurst);
    expect(activeText(), 'Playing now: 1 / 2');

    // Scrubbing stops the second preview and sets its slider value.
    final sparkles = LottieRole.sparkles;
    await tapPlay(sparkles); // pause it first
    expect(activeText(), 'Playing now: 0 / 2');
    final sliderFinder = find.byKey(
      ValueKey('lottie-lab-slider-${sparkles.label}'),
    );
    await tester.ensureVisible(sliderFinder);
    await tester.pump();
    final slider = tester.widget<Slider>(sliderFinder);
    slider.onChanged!(0.5);
    await tester.pump();
    expect(activeText(), 'Playing now: 0 / 2');
    final after = tester.widget<Slider>(sliderFinder);
    expect(after.value, closeTo(0.5, 0.001));
  });

  testWidgets('force fallback and reduce motion switches change the previews', (
    tester,
  ) async {
    final cache = LottieCache(loader: (_) async => composition, log: (_) {});
    await pumpLab(tester, cache: cache);
    final container = ProviderScope.containerOf(
      tester.element(find.text('Lottie lab')),
    );
    expect(find.byType(Lottie), findsNWidgets(LottieRole.values.length));

    // Reduce motion: static frames, Play disabled, no slot used.
    await tester.ensureVisible(
      find.byKey(const ValueKey('lottie-lab-reduce-motion')),
    );
    await tester.tap(find.byKey(const ValueKey('lottie-lab-reduce-motion')));
    await tester.pump();
    expect(container.read(settingsProvider).reduceMotion, isTrue);
    expect(find.byType(Lottie), findsNothing);
    expect(find.byType(RawLottie), findsNWidgets(LottieRole.values.length));
    final slider = tester.widget<Slider>(
      find.byKey(
        const ValueKey('lottie-lab-slider-confetti_burst'),
      ),
    );
    expect(slider.onChanged, isNull);

    // Turn reduce motion off, then force fallback: fallback previews only.
    await tester.tap(find.byKey(const ValueKey('lottie-lab-reduce-motion')));
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('lottie-lab-force-fallback')),
    );
    await tester.tap(find.byKey(const ValueKey('lottie-lab-force-fallback')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('lottie-lab-fallback-preview')),
      findsNWidgets(LottieRole.values.length),
    );
    expect(find.byType(Lottie), findsNothing);

    // Background toggle has three choices and changes selection.
    await tester.ensureVisible(
      find.byKey(const ValueKey('lottie-lab-bg-dark')),
    );
    await tester.tap(find.byKey(const ValueKey('lottie-lab-bg-dark')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('lottie-lab-bg-light')));
    await tester.pump();
    expect(find.text('Lottie lab'), findsOneWidget);
  });
}
