import 'dart:ui' show Offset;

import 'package:disedoku/features/map/application/map_controller.dart';
import 'package:disedoku/features/map/application/map_providers.dart';
import 'package:disedoku/features/map/domain/lucky_spots.dart';
import 'package:disedoku/features/map/domain/map_config.dart';
import 'package:disedoku/features/map/domain/path_geometry.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ProviderContainer container({
  int currentLevel = 1,
  int mapSeenLevel = 1,
  int highestCompleted = 0,
  Set<String> lucky = const {},
  int coins = 100,
}) {
  final c = ProviderContainer(
    overrides: [
      initialProfileProvider.overrideWithValue(
        PlayerProfile(
          currentLevel: currentLevel,
          highestCompleted: highestCompleted,
          mapSeenLevel: mapSeenLevel,
          luckySpotsFound: lucky,
          coins: coins,
        ).copyWith(),
      ),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('WalkTimeline', () {
    const width = 420.0;
    final p1 = PathGeometry.nodeCenter(1, width);
    final p2 = PathGeometry.nodeCenter(2, width);

    test('hop positions at t = 0, 0.5 and 1 follow the road', () {
      final a = WalkTimeline.sample(
        from: 1,
        to: 2,
        elapsedMs: 0,
        width: width,
      );
      expect(a.x, closeTo(p1.dx, 1e-6));
      expect(a.yUp, closeTo(p1.dy, 1e-6));
      expect(a.t, 0);
      expect(a.squash, 0);

      final b = WalkTimeline.sample(
        from: 1,
        to: 2,
        elapsedMs: MapConfig.hopDurationMs / 2,
        width: width,
      );
      final roadMid = PathGeometry.segmentPoint(1, 0.5, width);
      expect(b.t, closeTo(0.5, 1e-9));
      expect(b.x, closeTo(roadMid.dx, 1e-6));
      expect(b.yUp, closeTo(roadMid.dy + MapConfig.hopHeight, 1e-6));

      final c = WalkTimeline.sample(
        from: 1,
        to: 2,
        elapsedMs: MapConfig.hopDurationMs,
        width: width,
      );
      expect(c.x, closeTo(p2.dx, 1e-6));
      expect(c.yUp, closeTo(p2.dy, 1e-6));
      expect(c.t, 1);
      expect(c.squash, closeTo(0, 1e-9));
    });

    test('landing squash peaks near the end of a hop', () {
      final s = WalkTimeline.sample(
        from: 1,
        to: 2,
        elapsedMs: MapConfig.hopDurationMs * 0.9,
        width: width,
      );
      expect(s.squash, greaterThan(0));
      expect(s.squash, lessThanOrEqualTo(1));
    });

    test('hop duration is 320 ms and max 6 hops are shown', () {
      expect(WalkTimeline.hopCount(1, 2), 1);
      expect(WalkTimeline.durationMs(1, 2), MapConfig.hopDurationMs);
      expect(WalkTimeline.hopCount(1, 20), MapConfig.maxWalkHops);
      expect(WalkTimeline.startLevelFor(1, 20), 14);
      expect(WalkTimeline.hopCount(10, 12), 2);
      expect(WalkTimeline.hopCount(5, 5), 0);
      expect(WalkTimeline.durationMs(1, 20), 6 * MapConfig.hopDurationMs);
    });

    test('a multi-hop walk moves one level per hop', () {
      final hops = <int>{};
      for (var ms = 0.0; ms <= 3 * MapConfig.hopDurationMs; ms += 40) {
        final s = WalkTimeline.sample(
          from: 10,
          to: 13,
          elapsedMs: ms,
          width: width,
        );
        hops.add(s.hop);
        expect(s.toLevel, s.fromLevel + 1);
        expect(s.x, inInclusiveRange(width * 0.1, width * 0.9));
      }
      expect(hops, {0, 1, 2});
      final end = WalkTimeline.sample(
        from: 10,
        to: 13,
        elapsedMs: 99999,
        width: width,
      );
      expect(end.fromLevel, 12);
      expect(end.toLevel, 13);
      expect(end.t, 1);
    });

    test('clamps levels outside the map', () {
      final s = WalkTimeline.sample(
        from: 1,
        to: 10001,
        elapsedMs: 0,
        width: width,
      );
      expect(s.fromLevel, 9994);
      expect(s.toLevel, 9995);
    });
  });

  group('MapController', () {
    test('scroll target and selection', () {
      final c = container();
      final n = c.read(mapControllerProvider.notifier);
      n.requestScrollTo(500);
      expect(c.read(mapControllerProvider).scrollTarget, 500);
      expect(c.read(mapControllerProvider).scrollSeq, 1);
      n.selectNode(7);
      expect(c.read(mapControllerProvider).selectedLevel, 7);
      n.selectNode(null);
      expect(c.read(mapControllerProvider).selectedLevel, isNull);
    });

    test('walk request starts at mapSeenLevel and clamps to 6 hops', () {
      final c = container(currentLevel: 20, mapSeenLevel: 1);
      final n = c.read(mapControllerProvider.notifier);
      expect(n.requestWalkForProfile(), isTrue);
      expect(c.read(mapControllerProvider).walkFrom, 14);
      expect(c.read(mapControllerProvider).walkTo, 20);
      expect(c.read(mapControllerProvider).walkHops, 6);
      expect(n.requestWalkForProfile(), isTrue);
      n.advanceWalk(100);
      expect(c.read(mapControllerProvider).walkElapsedMs, 100);
    });

    test('no walk when mapSeenLevel equals currentLevel', () {
      final c = container(currentLevel: 7, mapSeenLevel: 7);
      final n = c.read(mapControllerProvider.notifier);
      expect(n.requestWalkForProfile(), isFalse);
      expect(c.read(mapControllerProvider).walking, isFalse);
    });

    test('finishWalk saves mapSeenLevel once and unlocks section start', () {
      final c = container(currentLevel: 101, mapSeenLevel: 100);
      final n = c.read(mapControllerProvider.notifier);
      n.requestWalkForProfile();
      final unlock = n.finishWalk();
      expect(unlock, 2);
      expect(c.read(profileProvider).mapSeenLevel, 101);
      expect(c.read(mapControllerProvider).unlockSection, 2);
      // A second finish call does not save again or repeat the unlock.
      expect(n.finishWalk(), 2);
      expect(c.read(profileProvider).mapSeenLevel, 101);
      n.finishUnlock();
      expect(c.read(mapControllerProvider).unlockSection, isNull);
    });

    test('finishWalk within a section has no unlock', () {
      final c = container(currentLevel: 7, mapSeenLevel: 5);
      final n = c.read(mapControllerProvider.notifier);
      n.requestWalkForProfile();
      expect(n.finishWalk(), isNull);
      expect(c.read(profileProvider).mapSeenLevel, 7);
    });

    test('saveSeenOnDispose stores the target once', () {
      final c = container(currentLevel: 4, mapSeenLevel: 1);
      final n = c.read(mapControllerProvider.notifier);
      n.requestWalkForProfile();
      n.advanceWalk(100);
      n.saveSeenOnDispose();
      expect(c.read(profileProvider).mapSeenLevel, 4);
      expect(c.read(mapControllerProvider).walking, isFalse);
      n.saveSeenOnDispose();
      expect(c.read(profileProvider).mapSeenLevel, 4);
    });

    test('lucky spot collect is idempotent and only when unlocked', () {
      final c = container(currentLevel: 2, coins: 100);
      final n = c.read(mapControllerProvider.notifier);
      final spots = LuckySpots.spotsForSection(1);
      // Section 1 spot 0 is between levels 6 and 7: locked at level 2.
      expect(n.collectLuckySpot(spots.first), isFalse);
      expect(c.read(profileProvider).coins, 100);

      final open = container(currentLevel: 100, coins: 100);
      final on = open.read(mapControllerProvider.notifier);
      expect(on.collectLuckySpot(spots[0]), isTrue);
      expect(open.read(profileProvider).coins, 130);
      expect(open.read(profileProvider).luckySpotsFound, {spots[0].id});
      // A second tap gives nothing.
      expect(on.collectLuckySpot(spots[0]), isFalse);
      expect(open.read(profileProvider).coins, 130);
      // Another spot still pays.
      expect(on.collectLuckySpot(spots[1]), isTrue);
      expect(open.read(profileProvider).coins, 160);
    });
  });
}

