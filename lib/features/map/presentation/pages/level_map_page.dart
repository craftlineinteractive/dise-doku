import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/game_economy_config.dart';
import '../../../../core/routing/app_navigation.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/back_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/backgrounds/flat_background.dart';
import '../../../../shared_widgets/dialogs/confirm_dialog.dart';
import '../../../../shared_widgets/feedback/confetti_layer.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/indicators/coin_indicator.dart';
import '../../../../shared_widgets/indicators/heart_indicator.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/layout/page_header.dart';
import '../../../../shared_widgets/panels/game_bottom_sheet.dart';
import '../../../game/application/level_start_gate.dart';
import '../../../game/data/in_progress_store.dart';
import '../../../hearts/application/hearts_controller.dart';
import '../../../profile/application/profile_controller.dart';
import '../../../settings/application/settings_controller.dart';
import '../../application/map_controller.dart';
import '../../application/map_providers.dart';
import '../../domain/lucky_spots.dart';
import '../../domain/map_config.dart';
import '../../domain/map_node_state.dart';
import '../../domain/path_geometry.dart';
import '../../domain/section_theme.dart';
import '../widgets/go_to_current_button.dart';
import '../widgets/level_start_sheet.dart';
import '../widgets/lucky_spot_widget.dart';
import '../widgets/map_avatar.dart';
import '../widgets/map_chunk.dart';
import '../widgets/section_banner.dart';

const double _unlockBannerStartMs = MapConfig.gateSlideMs;
const double _unlockBannerHoldEndMs =
    MapConfig.gateSlideMs + MapConfig.bannerInMs + MapConfig.bannerHoldMs;
const double _unlockTotalMs = _unlockBannerHoldEndMs + MapConfig.bannerOutMs;

/// The `/levels` page: reverse lazy list of 1000 chunks of 10 levels, 100
/// sections, one shared idle animation controller.
class LevelMapPage extends ConsumerStatefulWidget {
  const LevelMapPage({super.key, this.initialLevel});

  /// Debug lab can open the map centered on a level.
  final int? initialLevel;

  @override
  ConsumerState<LevelMapPage> createState() => _LevelMapPageState();
}

class _LevelMapPageState extends ConsumerState<LevelMapPage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: MapConfig.pulsePeriodMs.toInt()),
  );
  late final AnimationController _walk = AnimationController(vsync: this);
  late final AnimationController _unlock = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _unlockTotalMs.toInt()),
  );
  late final MapController _mapController;
  ScrollController? _scroll;
  double _width = 0;
  double _height = 0;
  int _currentLevel = 1;
  late int _lastSection;
  late final ValueNotifier<int> _section;
  final ValueNotifier<bool> _showGoCurrent = ValueNotifier<bool>(false);

  bool _arrivalFlowStarted = false;
  bool _walking = false;
  int? _leavingLevel;
  int _popTrigger = 0;
  int _currentPopTrigger = 0;
  int _lastHopShown = -1;
  double _gateOpen = 0;
  double _bannerSlide = 0;
  bool _showConfetti = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _mapController = ref.read(mapControllerProvider.notifier);
    final current =
        (widget.initialLevel ?? ref.read(profileProvider).currentLevel).clamp(
          1,
          MapConfig.totalLevels,
        );
    _lastSection = PathGeometry.sectionOf(current);
    _section = ValueNotifier<int>(_lastSection);
    _walk.addListener(_onWalkTick);
    _walk.addStatusListener(_onWalkStatus);
    _unlock.addListener(_onUnlockTick);
    _unlock.addStatusListener(_onUnlockStatus);
    _startPulse();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startArrivalFlow());
  }

  bool get _reduceMotion => ref.read(settingsProvider).reduceMotion;

  void _startPulse() {
    if (_reduceMotion) {
      _pulse.stop();
      _pulse.value = 0;
      return;
    }
    if (!_pulse.isAnimating) _pulse.repeat();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (ModalRoute.of(context)?.isCurrent ?? true) _startPulse();
    } else {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _walk.stop();
    _unlock.stop();
    _pulse.stop();
    _walk.removeListener(_onWalkTick);
    _walk.removeStatusListener(_onWalkStatus);
    _unlock.removeListener(_onUnlockTick);
    _unlock.removeStatusListener(_onUnlockStatus);
    // An interrupted walk still stores the target level, exactly once. The
    // provider change waits a microtask because dispose is mid-build.
    if (_walking) {
      Future<void>.microtask(_mapController.saveSeenOnDispose);
    }
    _scroll?.removeListener(_onScroll);
    _scroll?.dispose();
    _pulse.dispose();
    _walk.dispose();
    _unlock.dispose();
    _section.dispose();
    _showGoCurrent.dispose();
    super.dispose();
  }

  void _onScroll() {
    final scroll = _scroll;
    if (scroll == null || !scroll.hasClients || _height <= 0) return;
    final offset = scroll.offset;
    final section = PathGeometry.sectionAtViewportCenter(offset, _height);
    if (section != _lastSection) {
      _lastSection = section;
      _section.value = section;
    }
    final y = PathGeometry.screenY(_currentLevel, _height, offset);
    final show =
        y < MapConfig.goToCurrentEdgeTop ||
        y > _height - MapConfig.goToCurrentEdgeBottom;
    if (show != _showGoCurrent.value) _showGoCurrent.value = show;
  }

  void _ensureScroll(double width, double height) {
    _width = width;
    _height = height;
    if (_scroll != null) return;
    final total =
        MapConfig.startCapHeight +
        MapConfig.totalHeight +
        MapConfig.topCapHeight;
    final maxScroll = (total - height).clamp(0.0, double.infinity);
    final offset = PathGeometry.scrollOffsetForLevel(
      _currentLevel,
      viewportHeight: height,
      maxScrollExtent: maxScroll,
    );
    _scroll = ScrollController(initialScrollOffset: offset);
    _scroll!.addListener(_onScroll);
    final section = PathGeometry.sectionAtViewportCenter(offset, height);
    _lastSection = section;
    final y = PathGeometry.screenY(_currentLevel, height, offset);
    final show =
        y < MapConfig.goToCurrentEdgeTop ||
        y > height - MapConfig.goToCurrentEdgeBottom;
    // This runs inside the first layout build: notify after the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _section.value = section;
      _showGoCurrent.value = show;
    });
  }

  double get _maxScroll {
    final total =
        MapConfig.startCapHeight +
        MapConfig.totalHeight +
        MapConfig.topCapHeight;
    return (total - _height).clamp(0.0, double.infinity);
  }

  Future<void> _scrollTo(
    int level, {
    bool immediate = false,
    double durationMs = MapConfig.goToCurrentDurationMs,
  }) async {
    final scroll = _scroll;
    if (scroll == null || !scroll.hasClients) return;
    final target = PathGeometry.scrollOffsetForLevel(
      level,
      viewportHeight: _height,
      maxScrollExtent: _maxScroll,
    );
    if (immediate || _reduceMotion) {
      scroll.jumpTo(target);
      return;
    }
    await scroll.animateTo(
      target,
      duration: Duration(milliseconds: durationMs.toInt()),
      curve: Curves.easeOut,
    );
  }

  // ---- Walk and section unlock -------------------------------------------

  void _startArrivalFlow() {
    if (!mounted || _arrivalFlowStarted) return;
    _arrivalFlowStarted = true;
    final profile = ref.read(profileProvider);
    final current = profile.currentLevel.clamp(1, MapConfig.totalLevels);
    if (_reduceMotion) {
      if (current > profile.mapSeenLevel) {
        ref
            .read(profileProvider.notifier)
            .commit(profile.copyWith(mapSeenLevel: current));
        ref.read(profileProvider.notifier).flush();
      }
      return;
    }
    final started = ref
        .read(mapControllerProvider.notifier)
        .requestWalkForProfile();
    if (!started) return;
    final state = ref.read(mapControllerProvider);
    _walking = true;
    _leavingLevel = state.walkFrom;
    _lastHopShown = 0;
    _popTrigger++;
    _walk.duration = Duration(milliseconds: state.walkDurationMs.round());
    _walk.forward(from: 0);
    setState(() {});
  }

  void _onWalkTick() {
    if (!_walking) return;
    final notifier = ref.read(mapControllerProvider.notifier);
    final state = ref.read(mapControllerProvider);
    final elapsed = _walk.value * state.walkDurationMs;
    notifier.advanceWalk(elapsed);
    final sample = WalkTimeline.sample(
      from: state.walkFrom,
      to: state.walkTo,
      elapsedMs: elapsed,
      width: _width,
    );
    if (sample.hop != _lastHopShown) {
      _lastHopShown = sample.hop;
      setState(() {
        _leavingLevel = sample.fromLevel;
        _popTrigger++;
      });
    }
    // Camera follows the avatar and stays 100 ms behind it.
    final scroll = _scroll;
    if (scroll != null && scroll.hasClients) {
      final camMs = (elapsed - MapConfig.cameraLagMs).clamp(0.0, elapsed);
      final cam = WalkTimeline.sample(
        from: state.walkFrom,
        to: state.walkTo,
        elapsedMs: camMs,
        width: _width,
      );
      final distance = MapConfig.startCapHeight + cam.yUp;
      final target = (distance - _height * (1 - MapConfig.viewportTargetRatio))
          .clamp(0.0, _maxScroll);
      scroll.jumpTo(target);
    }
  }

  void _onWalkStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_walking) return;
    _walking = false;
    final unlock = ref.read(mapControllerProvider.notifier).finishWalk();
    ref.read(mapControllerProvider.notifier).arrivalTick();
    setState(() {
      _leavingLevel = null;
      _currentPopTrigger++;
    });
    if (unlock != null) {
      ref.read(mapControllerProvider.notifier).unlockCelebration();
      _showConfetti = true;
      _unlock.forward(from: 0);
      _scrollTo(_currentLevel, durationMs: MapConfig.sectionScrollMs);
    }
  }

  void _onUnlockTick() {
    final elapsed = _unlock.value * _unlockTotalMs;
    final gate = (elapsed / MapConfig.gateSlideMs).clamp(0.0, 1.0);
    double banner;
    if (elapsed < _unlockBannerStartMs) {
      banner = 0;
    } else if (elapsed < _unlockBannerStartMs + MapConfig.bannerInMs) {
      final t = (elapsed - _unlockBannerStartMs) / MapConfig.bannerInMs;
      banner = Curves.easeOut.transform(t.clamp(0.0, 1.0));
    } else if (elapsed < _unlockBannerHoldEndMs) {
      banner = 1;
    } else {
      final t = ((elapsed - _unlockBannerHoldEndMs) / MapConfig.bannerOutMs)
          .clamp(0.0, 1.0);
      banner = 1 - Curves.easeIn.transform(t);
    }
    setState(() {
      _gateOpen = gate;
      _bannerSlide = banner;
    });
  }

  void _collectLucky(LuckySpot spot) {
    final before = ref.read(profileProvider).luckySpotsFound;
    final spots = LuckySpots.spotsForSection(spot.section);
    final hadAll = spots.every((s) => before.contains(s.id));
    final ok = _mapController.collectLuckySpot(spot);
    if (!ok) return;
    final after = ref.read(profileProvider).luckySpotsFound;
    if (!hadAll && spots.every((s) => after.contains(s.id))) {
      showGameToast(context, context.l10n.mapLuckyAllFound);
    }
  }

  void _onUnlockStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    ref.read(mapControllerProvider.notifier).finishUnlock();
    setState(() {
      _gateOpen = 0;
      _bannerSlide = 0;
      _showConfetti = false;
    });
  }

  Future<void> _openNode(int level, MapNodeState state) async {
    if (state.isLocked) {
      final n = _currentLevel.clamp(1, MapConfig.totalLevels);
      showGameToast(context, context.l10n.mapCompleteFirst(n));
      return;
    }
    final profile = ref.read(profileProvider);
    await showGameBottomSheet<void>(
      context,
      child: Builder(
        builder: (sheetContext) => LevelStartSheet(
          level: level,
          stars: profile.starsFor(level),
          isChestLevel: state.hasChest,
          onPlay: () {
            Navigator.of(sheetContext).pop();
            _startFromMap(level);
          },
        ),
      ),
    );
  }

  /// Shows the leave-progress confirm only when a saved game belongs to a
  /// different level, then uses the same heart gate as Home PLAY.
  Future<void> _startFromMap(int level) async {
    if (!mounted) return;
    final saved = await ref.read(inProgressStoreProvider).load();
    if (!mounted) return;
    if (saved != null && saved.level != level && !saved.game.isOver) {
      var proceed = false;
      await ConfirmDialog.show(
        context,
        title: context.l10n.mapLeaveProgressTitle,
        message: context.l10n.mapLeaveProgressBody(saved.level),
        onConfirm: () {
          proceed = true;
        },
      );
      if (!mounted || !proceed) return;
    }
    if (!mounted) return;
    await startLevelWithHeartGate(context: context, ref: ref, level: level);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final hearts = ref.watch(heartsProvider);
    ref.watch(heartTickerProvider);
    final now = ref.watch(clockProvider).now().toUtc();
    final unlimited = hearts.isUnlimitedAt(now);
    final reduceMotion = ref.watch(
      settingsProvider.select((s) => s.reduceMotion),
    );
    _currentLevel =
        widget.initialLevel ??
        profile.currentLevel.clamp(1, MapConfig.totalLevels);
    final currentTheme = themeFor(PathGeometry.sectionOf(_currentLevel));
    final mapRead = ref.read(mapControllerProvider);
    final unlockSection = mapRead.unlockSection;
    final showGeometry = ref.watch(
      mapLabProvider.select((s) => s.showGeometry),
    );
    final l10n = context.l10n;

    ref.listen<MapState>(mapControllerProvider, (previous, next) {
      if (previous?.scrollSeq != next.scrollSeq && next.scrollTarget != null) {
        _scrollTo(next.scrollTarget!);
      }
    });

    return BackScope(
      routeKey: AppRoutes.levelsPath,
      child: GameScaffold(
        background: FlatBackground(color: currentTheme.bgTop),
        padding: EdgeInsets.zero,
        topBar: ValueListenableBuilder<int>(
          valueListenable: _section,
          builder: (context, section, _) {
            final done =
                (profile.highestCompleted -
                        (section - 1) * MapConfig.levelsPerSection)
                    .clamp(0, MapConfig.levelsPerSection);
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PageHeader(
                    title: l10n.mapSectionTitle(section),
                    titleColor: currentTheme.titleOnBackground,
                    onBack: () => context.backOrHome(),
                    trailing: [
                      CoinIndicator(value: profile.coins, iconSize: 15),
                      HeartIndicator(
                        count: unlimited
                            ? GameEconomyConfig.maxHearts
                            : hearts.count,
                        max: GameEconomyConfig.maxHearts,
                        unlimited: unlimited,
                        size: 18,
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Container(
                      key: const ValueKey<String>('map-progress-pill'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color:
                            currentTheme.titleOnBackground ==
                                const Color(0xFFFFFFFF)
                            ? kMapCream.withValues(alpha: 0.18)
                            : AppColors.navy.withValues(alpha: 0.10),
                        borderRadius: AppRadii.pillAll,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.mapProgress(done),
                            key: const ValueKey<String>('map-progress-text'),
                            style: AppTextStyles.caption.copyWith(
                              color: currentTheme.titleOnBackground,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          MapSparkleGlyph(size: 12, color: AppColors.gold),
                          const SizedBox(width: 3),
                          Text(
                            l10n.mapLuckyProgress(
                              LuckySpots.spotsForSection(section)
                                  .where(
                                    (s) =>
                                        profile.luckySpotsFound.contains(s.id),
                                  )
                                  .length,
                            ),
                            key: const ValueKey<String>('map-lucky-text'),
                            style: AppTextStyles.caption.copyWith(
                              color: currentTheme.titleOnBackground,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            _ensureScroll(width, height);
            final scroll = _scroll!;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                ListView.builder(
                  key: const ValueKey<String>('map-list'),
                  controller: scroll,
                  reverse: true,
                  scrollCacheExtent: const ScrollCacheExtent.pixels(
                    MapConfig.cacheExtent,
                  ),
                  itemCount: MapConfig.chunkCount + 2,
                  itemExtentBuilder: (index, _) {
                    if (index == 0) return MapConfig.startCapHeight;
                    if (index == MapConfig.chunkCount + 1) {
                      return MapConfig.topCapHeight;
                    }
                    return MapConfig.chunkHeight;
                  },
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return SizedBox(
                        key: const ValueKey<String>('map-start-cap'),
                        height: MapConfig.startCapHeight,
                        width: width,
                      );
                    }
                    if (index == MapConfig.chunkCount + 1) {
                      return _TopCap(
                        width: width,
                        allDone: allLevelsDone(profile),
                      );
                    }
                    final chunkIndex = index - 1;
                    final section =
                        chunkIndex ~/ MapConfig.chunksPerSection + 1;
                    final theme = themeFor(section);
                    return AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, _) => MapChunk(
                        key: ValueKey<String>('map-chunk-$chunkIndex'),
                        chunkIndex: chunkIndex,
                        width: width,
                        theme: theme,
                        profile: profile,
                        pulse: reduceMotion ? 0 : _pulse.value,
                        gateOpen: _gateOpen,
                        unlockSection: unlockSection,
                        leavingLevel: _leavingLevel,
                        popTrigger: _popTrigger,
                        currentPopTrigger: _currentPopTrigger,
                        onNodeTap: _openNode,
                        onLuckyTap: _collectLucky,
                        collectedSpotId: mapRead.lastCollectedSpotId,
                        luckySeq: mapRead.luckySeq,
                        showGeometry: showGeometry,
                      ),
                    );
                  },
                ),
                _buildAvatar(width, height, reduceMotion, scroll),
                if (_showConfetti)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 260,
                    child: IgnorePointer(
                      child: ConfettiLayer(
                        key: ValueKey<String>('map-unlock-confetti'),
                        autoPlay: !reduceMotion,
                      ),
                    ),
                  ),
                if (_bannerSlide > 0 && unlockSection != null)
                  Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.lg,
                    right: AppSpacing.lg,
                    child: Center(
                      child: SectionBanner(
                        section: unlockSection,
                        theme: themeFor(unlockSection),
                        slide: _bannerSlide,
                      ),
                    ),
                  ),
                Positioned(
                  right: AppSpacing.lg,
                  bottom: AppSpacing.xl,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _showGoCurrent,
                    builder: (context, show, _) => show
                        ? GoToCurrentButton(
                            onPressed: () => _scrollTo(_currentLevel),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAvatar(
    double width,
    double height,
    bool reduceMotion,
    ScrollController scroll,
  ) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulse, scroll, _walk]),
      builder: (context, _) {
        final state = ref.read(mapControllerProvider);
        final offset = scroll.hasClients ? scroll.offset : 0.0;
        double x;
        double yUp;
        double squash = 0;
        if (state.walking) {
          final sample = WalkTimeline.sample(
            from: state.walkFrom,
            to: state.walkTo,
            elapsedMs: state.walkElapsedMs,
            width: width,
          );
          x = sample.x;
          yUp = sample.yUp;
          squash = sample.squash;
        } else {
          final center = PathGeometry.nodeCenter(_currentLevel, width);
          x = center.dx;
          yUp = center.dy;
        }
        final screenY = height + offset - (MapConfig.startCapHeight + yUp);
        return Positioned(
          left: x - MapAvatar.boxSize / 2,
          top: screenY - MapAvatar.boxSize / 2,
          child: IgnorePointer(
            child: MapAvatar(
              key: const ValueKey<String>('map-avatar'),
              pulse: reduceMotion ? 0 : _pulse.value,
              squash: squash,
              reduceMotion: reduceMotion,
            ),
          ),
        );
      },
    );
  }
}

class _TopCap extends StatelessWidget {
  const _TopCap({required this.width, required this.allDone});

  final double width;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey<String>('map-top-cap'),
      width: width,
      height: MapConfig.topCapHeight,
      child: allDone
          ? Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: AppRadii.pillAll,
                ),
                child: Text(
                  context.l10n.allLevelsCompleted,
                  style: AppTextStyles.caption.copyWith(color: AppColors.cream),
                ),
              ),
            )
          : null,
    );
  }
}
