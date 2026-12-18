import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/game_economy_config.dart';
import '../../../../core/routing/app_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/backgrounds/flat_background.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/indicators/coin_indicator.dart';
import '../../../../shared_widgets/indicators/heart_indicator.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/layout/page_header.dart';
import '../../../hearts/application/hearts_controller.dart';
import '../../../profile/application/profile_controller.dart';
import '../../../settings/application/settings_controller.dart';
import '../../application/map_controller.dart';
import '../../application/map_providers.dart';
import '../../domain/map_config.dart';
import '../../domain/map_node_state.dart';
import '../../domain/path_geometry.dart';
import '../../domain/section_theme.dart';
import '../widgets/go_to_current_button.dart';
import '../widgets/map_chunk.dart';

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
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: MapConfig.pulsePeriodMs.toInt()),
  );
  ScrollController? _scroll;
  double _height = 0;
  int _currentLevel = 1;
  late int _lastSection;
  late final ValueNotifier<int> _section;
  final ValueNotifier<bool> _showGoCurrent = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final current = (widget.initialLevel ??
            ref.read(profileProvider).currentLevel)
        .clamp(1, MapConfig.totalLevels);
    _lastSection = PathGeometry.sectionOf(current);
    _section = ValueNotifier<int>(_lastSection);
    _startPulse();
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
    _scroll?.removeListener(_onScroll);
    _scroll?.dispose();
    _pulse.dispose();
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
    final show = y < MapConfig.goToCurrentEdgeTop ||
        y > _height - MapConfig.goToCurrentEdgeBottom;
    if (show != _showGoCurrent.value) _showGoCurrent.value = show;
  }

  void _ensureScroll(double width, double height) {
    if (_scroll != null) return;
    final total = MapConfig.startCapHeight +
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
    _height = height;
    final section = PathGeometry.sectionAtViewportCenter(offset, height);
    _lastSection = section;
    final y = PathGeometry.screenY(_currentLevel, height, offset);
    final show = y < MapConfig.goToCurrentEdgeTop ||
        y > height - MapConfig.goToCurrentEdgeBottom;
    // This runs inside the first layout build: notify after the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _section.value = section;
      _showGoCurrent.value = show;
    });
  }

  double get _maxScroll {
    final total = MapConfig.startCapHeight +
        MapConfig.totalHeight +
        MapConfig.topCapHeight;
    return (total - _height).clamp(0.0, double.infinity);
  }

  Future<void> _scrollTo(int level, {bool immediate = false}) async {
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
      duration: Duration(
        milliseconds: MapConfig.goToCurrentDurationMs.toInt(),
      ),
      curve: Curves.easeOut,
    );
  }

  void _openNode(int level, MapNodeState state) {
    if (state.isLocked) {
      final n = _currentLevel.clamp(1, MapConfig.totalLevels);
      showGameToast(context, context.l10n.mapCompleteFirst(n));
      return;
    }
    // The start sheet is wired in step 4.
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
    _currentLevel = widget.initialLevel ??
        (profile.currentLevel.clamp(1, MapConfig.totalLevels));
    final currentTheme = themeFor(PathGeometry.sectionOf(_currentLevel));
    final l10n = context.l10n;

    ref.listen<MapState>(mapControllerProvider, (previous, next) {
      if (previous?.scrollSeq != next.scrollSeq &&
          next.scrollTarget != null) {
        _scrollTo(next.scrollTarget!);
      }
    });

    return GameScaffold(
      background: FlatBackground(color: currentTheme.bgTop),
      padding: EdgeInsets.zero,
      topBar: ValueListenableBuilder<int>(
        valueListenable: _section,
        builder: (context, section, _) {
          final done = (profile.highestCompleted -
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
                      color: currentTheme.titleOnBackground == kMapCream
                          ? kMapCream.withValues(alpha: 0.20)
                          : AppColors.navy.withValues(alpha: 0.10),
                      borderRadius: AppRadii.pillAll,
                    ),
                    child: Text(
                      l10n.mapProgress(done),
                      style: AppTextStyles.caption.copyWith(
                        color: currentTheme.titleOnBackground,
                        fontWeight: FontWeight.w700,
                      ),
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
            children: [
              ListView.builder(
                key: const ValueKey<String>('map-list'),
                controller: scroll,
                reverse: true,
                scrollCacheExtent:
                    const ScrollCacheExtent.pixels(MapConfig.cacheExtent),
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
                      theme: themeFor(MapConfig.sections),
                      allDone: allLevelsDone(profile),
                    );
                  }
                  final chunkIndex = index - 1;
                  final section = chunkIndex ~/ MapConfig.chunksPerSection + 1;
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
                      gateOpen: 0,
                      onNodeTap: _openNode,
                    ),
                  );
                },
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
    );
  }
}

class _TopCap extends StatelessWidget {
  const _TopCap({
    required this.width,
    required this.theme,
    required this.allDone,
  });

  final double width;
  final SectionTheme theme;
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
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.cream,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
