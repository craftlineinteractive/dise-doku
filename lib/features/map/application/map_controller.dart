import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/feedback/app_game_events.dart';
import '../../../core/feedback/ui_feedback_provider.dart';
import '../../../core/time/clock_provider.dart';
import '../../profile/application/economy_service.dart';
import '../../profile/application/profile_controller.dart';
import '../domain/lucky_spots.dart';
import '../domain/map_config.dart';
import '../domain/path_geometry.dart';

/// UI state of the map: scroll request, selected node and walk request.
class MapState extends Equatable {
  const MapState({
    this.scrollTarget,
    this.scrollSeq = 0,
    this.selectedLevel,
    this.walking = false,
    this.walkFrom = 1,
    this.walkTo = 1,
    this.walkElapsedMs = 0,
    this.unlockSection,
    this.lastCollectedSpotId,
    this.luckySeq = 0,
  });

  final int? scrollTarget;
  final int scrollSeq;
  final int? selectedLevel;
  final bool walking;
  final int walkFrom;
  final int walkTo;
  final double walkElapsedMs;

  /// Section whose unlock moment is playing, or null.
  final int? unlockSection;

  /// Last lucky spot id collected, with a counter for the collect animation.
  final String? lastCollectedSpotId;
  final int luckySeq;

  int get walkHops => walkTo - walkFrom;

  double get walkDurationMs =>
      walkHops * MapConfig.hopDurationMs;

  MapState copyWith({
    int? scrollTarget,
    bool clearScrollTarget = false,
    int? scrollSeq,
    int? selectedLevel,
    bool clearSelectedLevel = false,
    bool? walking,
    int? walkFrom,
    int? walkTo,
    double? walkElapsedMs,
    int? unlockSection,
    bool clearUnlockSection = false,
    String? lastCollectedSpotId,
    int? luckySeq,
  }) => MapState(
    scrollTarget: clearScrollTarget ? null : (scrollTarget ?? this.scrollTarget),
    scrollSeq: scrollSeq ?? this.scrollSeq,
    selectedLevel:
        clearSelectedLevel ? null : (selectedLevel ?? this.selectedLevel),
    walking: walking ?? this.walking,
    walkFrom: walkFrom ?? this.walkFrom,
    walkTo: walkTo ?? this.walkTo,
    walkElapsedMs: walkElapsedMs ?? this.walkElapsedMs,
    unlockSection: clearUnlockSection
        ? null
        : (unlockSection ?? this.unlockSection),
    lastCollectedSpotId:
        lastCollectedSpotId ?? this.lastCollectedSpotId,
    luckySeq: luckySeq ?? this.luckySeq,
  );

  @override
  List<Object?> get props => [
    scrollTarget,
    scrollSeq,
    selectedLevel,
    walking,
    walkFrom,
    walkTo,
    walkElapsedMs,
    unlockSection,
    lastCollectedSpotId,
    luckySeq,
  ];
}

/// One frame of the avatar walk along the road spline.
class WalkSample {
  const WalkSample({
    required this.fromLevel,
    required this.toLevel,
    required this.t,
    required this.x,
    required this.yUp,
    required this.hop,
    required this.squash,
  });

  final int fromLevel;
  final int toLevel;

  /// Progress of the current hop, 0..1.
  final double t;
  final double x;

  /// Map y measured up from the bottom, arc included.
  final double yUp;

  /// Global hop index from the start of the walk.
  final int hop;

  /// Vertical scale for the landing squash.
  final double squash;
}

/// Pure walk timeline: one hop per level, 320 ms each, along the road.
abstract final class WalkTimeline {
  static int startLevelFor(int from, int to) {
    final f = from.clamp(1, MapConfig.totalLevels);
    final t = to.clamp(1, MapConfig.totalLevels);
    if (t <= f) return t;
    final earliest = t - MapConfig.maxWalkHops;
    return f < earliest ? earliest : f;
  }

  static int hopCount(int from, int to) {
    final start = startLevelFor(from, to);
    final t = to.clamp(1, MapConfig.totalLevels);
    return t > start ? t - start : 0;
  }

  static double durationMs(int from, int to) =>
      hopCount(from, to) * MapConfig.hopDurationMs;

  /// Sample at [elapsedMs] of the walk from [from] to [to].
  static WalkSample sample({
    required int from,
    required int to,
    required double elapsedMs,
    required double width,
  }) {
    final start = startLevelFor(from, to);
    final target = to.clamp(1, MapConfig.totalLevels);
    final hops = target > start ? target - start : 0;
    if (hops == 0) {
      final c = PathGeometry.nodeCenter(target, width);
      return WalkSample(
        fromLevel: target,
        toLevel: target,
        t: 1,
        x: c.dx,
        yUp: c.dy,
        hop: 0,
        squash: 0,
      );
    }
    final total = hops * MapConfig.hopDurationMs;
    final clamped = elapsedMs.clamp(0.0, total);
    final hop = ((clamped / MapConfig.hopDurationMs).floor()).clamp(
      0,
      hops - 1,
    );
    final localMs = clamped - hop * MapConfig.hopDurationMs;
    final t = (localMs / MapConfig.hopDurationMs).clamp(0.0, 1.0);
    final fromLevel = start + hop;
    final toLevel = fromLevel + 1;
    final along = PathGeometry.segmentPoint(fromLevel, t, width);
    final arc = MapConfig.hopHeight * (t >= 1 ? 0.0 : _sinPi(t));
    // Landing squash in the last fifth of the hop.
    final landing = t < 0.8 ? 0.0 : (t - 0.8) / 0.2;
    final squash = landing <= 0 ? 0.0 : _sinPi(landing);
    return WalkSample(
      fromLevel: fromLevel,
      toLevel: toLevel,
      t: t,
      x: along.dx,
      yUp: along.dy + arc,
      hop: hop,
      squash: squash,
    );
  }

  static double _sinPi(double t) {
    // Short, dependency-free sine for the arc and squash.
    final x = (t - 0.5) * 3.141592653589793;
    final c = x * x;
    final sinHalf = 1 - c / 2 + c * c / 24;
    return sinHalf;
  }
}

/// Map controller: scroll target, selected node, the walk request, unlock
/// moment and lucky spot taps. Every toolbar action goes through here.
class MapController extends Notifier<MapState> {
  @override
  MapState build() => const MapState();

  /// Asks the page to scroll to [level].
  void requestScrollTo(int level) {
    final l = level.clamp(1, MapConfig.totalLevels);
    state = state.copyWith(scrollTarget: l, scrollSeq: state.scrollSeq + 1);
  }

  void selectNode(int? level) {
    if (level == null) {
      state = state.copyWith(clearSelectedLevel: true);
      return;
    }
    state = state.copyWith(selectedLevel: level);
  }

  /// Plans a walk from `mapSeenLevel` to the current level. Returns true when
  /// the avatar should walk.
  bool requestWalkForProfile() {
    final profile = ref.read(profileProvider);
    final to = profile.currentLevel.clamp(1, MapConfig.totalLevels);
    final from = profile.mapSeenLevel.clamp(1, MapConfig.totalLevels);
    if (to <= from) {
      state = state.copyWith(
        walking: false,
        walkFrom: to,
        walkTo: to,
        walkElapsedMs: 0,
        clearUnlockSection: true,
      );
      return false;
    }
    final start = WalkTimeline.startLevelFor(from, to);
    state = state.copyWith(
      walking: true,
      walkFrom: start,
      walkTo: to,
      walkElapsedMs: 0,
      clearUnlockSection: true,
    );
    return true;
  }

  void advanceWalk(double elapsedMs) {
    if (!state.walking) return;
    state = state.copyWith(walkElapsedMs: elapsedMs);
  }

  /// Arrival after the last hop. Saves mapSeenLevel = walkTo exactly once and
  /// returns the section to unlock, if the arrival starts a new section.
  int? finishWalk() {
    if (!state.walking) return state.unlockSection;
    final arrived = state.walkTo;
    state = state.copyWith(walking: false, walkElapsedMs: state.walkDurationMs);
    final profile = ref.read(profileProvider);
    if (arrived > profile.mapSeenLevel) {
      ref
          .read(profileProvider.notifier)
          .commit(profile.copyWith(mapSeenLevel: arrived));
      ref.read(profileProvider.notifier).flush();
    }
    final unlock = _unlockSectionFor(arrived) != null
        ? arrived ~/ MapConfig.levelsPerSection + 1
        : null;
    if (unlock != null) state = state.copyWith(unlockSection: unlock);
    return unlock;
  }

  void finishUnlock() {
    if (state.unlockSection == null) return;
    state = state.copyWith(clearUnlockSection: true);
  }

  int? _unlockSectionFor(int level) {
    if (level <= 1) return null;
    return (level - 1) % MapConfig.levelsPerSection == 0 ? level : null;
  }

  /// Called on page dispose: an interrupted walk still stores the target so
  /// the walk never replays on the next visit.
  void saveSeenOnDispose() {
    if (!state.walking) return;
    final arrived = state.walkTo;
    state = state.copyWith(walking: false);
    final profile = ref.read(profileProvider);
    if (arrived > profile.mapSeenLevel) {
      ref
          .read(profileProvider.notifier)
          .commit(profile.copyWith(mapSeenLevel: arrived));
      ref.read(profileProvider.notifier).flush();
    }
  }

  /// Collects a lucky spot once, credits coins through the economy service
  /// (idempotent grant id) and records it in the profile. False when locked,
  /// already found, or already granted.
  bool collectLuckySpot(LuckySpot spot) {
    final profile = ref.read(profileProvider);
    if (!spot.isUnlockedAt(profile.currentLevel)) return false;
    if (profile.luckySpotsFound.contains(spot.id)) return false;
    final result = ref.read(economyServiceProvider).applyGrant(
      grantId: spot.grantId,
      coins: spot.reward,
      also: (p) => p.copyWith(
        luckySpotsFound: {...p.luckySpotsFound, spot.id},
      ),
    );
    if (result is! Success) return false;
    state = state.copyWith(
      lastCollectedSpotId: spot.id,
      luckySeq: state.luckySeq + 1,
    );
    ref.read(gameEventsProvider).coinsEarned();
    ref.read(uiFeedbackProvider).lightImpact();
    return true;
  }

  /// Haptic tick at the end of the avatar walk.
  void arrivalTick() {
    ref.read(uiFeedbackProvider).lightImpact();
  }

  /// Section unlock jingle and success haptic.
  void unlockCelebration() {
    final events = ref.read(gameEventsProvider);
    events.rewardClaimed(includesCoins: false);
  }

  /// Debug helper: forget mapSeenLevel so the next open walks.
  void resetSeenLevel() {
    final profile = ref.read(profileProvider);
    ref
        .read(profileProvider.notifier)
        .commit(profile.copyWith(mapSeenLevel: profile.currentLevel));
  }

  /// Test and lab helper: current time is available through the clock.
  DateTime nowUtc() => ref.read(clockProvider).now().toUtc();
}
