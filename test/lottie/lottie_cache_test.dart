import 'dart:async';

import 'package:disedoku/shared_widgets/lottie/lottie_cache.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_role.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' hide LottieCache;

import 'lottie_fixtures.dart';

void main() {
  test('memoizes one load per role', () async {
    final composition = await testComposition();
    var loads = 0;
    final cache = LottieCache(
      loader: (role) async {
        loads++;
        return composition;
      },
    );
    final a = await cache.composition(LottieRole.confettiBurst);
    final b = await cache.composition(LottieRole.confettiBurst);
    expect(a, same(composition));
    expect(b, same(composition));
    expect(loads, 1);
    expect(cache.loadCount(LottieRole.confettiBurst), 1);
    expect(cache.isMemoized(LottieRole.confettiBurst), isTrue);
  });

  test('different roles load separately', () async {
    var loads = 0;
    final cache = LottieCache(
      loader: (role) async {
        loads++;
        return null;
      },
    );
    await cache.composition(LottieRole.chestOpen);
    await cache.composition(LottieRole.coinsBurst);
    expect(loads, 2);
  });

  test('missing file returns null, warns once, never throws', () async {
    final logs = <String>[];
    var loads = 0;
    final cache = LottieCache(
      loader: (role) async {
        loads++;
        throw StateError('Unable to load asset: x');
      },
      log: logs.add,
    );
    final first = await cache.composition(LottieRole.heartBreak);
    final second = await cache.composition(LottieRole.heartBreak);
    final other = await cache.composition(LottieRole.heartRefill);
    expect(first, isNull);
    expect(second, isNull);
    expect(other, isNull);
    expect(loads, 2, reason: 'failed role is memoized too');
    expect(logs.where((l) => l.contains('heart_break')), hasLength(1));
    expect(logs.where((l) => l.contains('heart_refill')), hasLength(1));
    expect(cache.hasWarned(LottieRole.heartBreak), isTrue);
  });

  test('null composition from the loader warns once', () async {
    final logs = <String>[];
    final cache = LottieCache(loader: (role) async => null, log: logs.add);
    expect(await cache.composition(LottieRole.sparkles), isNull);
    expect(logs, hasLength(1));
    expect(logs.single, contains('sparkles'));
  });

  test('preload starts loads in order and does not block', () async {
    final order = <LottieRole>[];
    final completer = Completer<LottieComposition?>();
    final cache = LottieCache(
      loader: (role) {
        order.add(role);
        return completer.future;
      },
    );
    cache.preload([LottieRole.confettiBurst, LottieRole.chestOpen]);
    expect(order, [LottieRole.confettiBurst, LottieRole.chestOpen]);
    cache.preload([LottieRole.confettiBurst, LottieRole.chestOpen]);
    expect(order, hasLength(2), reason: 'preload is memoized');
    completer.complete(null);
    await Future<void>.delayed(Duration.zero);
  });

  test('default loader returns null for a missing asset', () async {
    final logs = <String>[];
    final cache = LottieCache(log: logs.add);
    final result = await cache.composition(LottieRole.tutorialHand);
    expect(result, isNull);
    expect(logs, hasLength(1));
    expect(logs.single, contains('tutorial_hand'));
  });
}
