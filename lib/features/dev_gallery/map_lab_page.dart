import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../map/application/map_providers.dart';
import '../map/domain/map_config.dart';
import '../map/domain/section_theme.dart';
import '../profile/application/economy_service.dart';
import '../profile/application/profile_controller.dart';
import '../settings/application/settings_controller.dart';
import '../../shared_widgets/buttons/game_button.dart';
import '../../shared_widgets/layout/game_scaffold.dart';
import '../../shared_widgets/layout/page_header.dart';

/// Debug-only map lab: jump to any level, inspect the 100 section themes,
/// simulate a complete level, a walk, a section unlock, toggle debug overlays
/// and read frame times. Reach it at `/dev/map-lab` (kDebugMode only).
class MapLabPage extends ConsumerStatefulWidget {
  const MapLabPage({super.key});

  @override
  ConsumerState<MapLabPage> createState() => _MapLabPageState();
}

class _MapLabPageState extends ConsumerState<MapLabPage> {
  final TextEditingController _level = TextEditingController(text: '1');
  final TextEditingController _from = TextEditingController(text: '1');
  final TextEditingController _to = TextEditingController(text: '7');
  String _message = '';
  int _frames = 0;
  double _buildMs = 0;
  double _rasterMs = 0;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    _level.dispose();
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!mounted || timings.isEmpty) return;
    var build = 0.0;
    var raster = 0.0;
    for (final t in timings) {
      build += t.buildDuration.inMicroseconds / 1000;
      raster += t.rasterDuration.inMicroseconds / 1000;
    }
    setState(() {
      _frames = timings.length;
      _buildMs = build / timings.length;
      _rasterMs = raster / timings.length;
    });
  }

  int _levelValue() =>
      (int.tryParse(_level.text.trim()) ?? 1).clamp(1, MapConfig.totalLevels);

  Future<void> _flush() async => ref.read(profileProvider.notifier).flush();

  Future<void> _jump() async {
    final level = _levelValue();
    await context.push(
      Uri(
        path: AppRoutes.levelsPath,
        queryParameters: {'level': '$level'},
      ).toString(),
    );
  }

  void _stepSection(int delta) {
    final section = ((_levelValue() - 1) ~/ 100 + 1 + delta).clamp(1, 100);
    _level.text = '${(section - 1) * 100 + 1}';
    setState(() => _message = 'Section $section');
  }

  Future<void> _complete() async {
    final level = _levelValue();
    final result = ref.read(economyServiceProvider).completeLevel(level, 3);
    await _flush();
    if (!mounted) return;
    setState(() => _message = 'Complete $level: ${result.runtimeType}');
  }

  Future<void> _playWalk() async {
    final a = (int.tryParse(_from.text.trim()) ?? 1).clamp(
      1,
      MapConfig.totalLevels,
    );
    final b = (int.tryParse(_to.text.trim()) ?? a).clamp(
      1,
      MapConfig.totalLevels,
    );
    final profile = ref.read(profileProvider);
    ref
        .read(profileProvider.notifier)
        .commit(profile.copyWith(mapSeenLevel: a, currentLevel: b));
    await _flush();
    if (!mounted) return;
    await context.push(AppRoutes.levelsPath);
  }

  Future<void> _unlockMoment() async {
    final level = _levelValue();
    final section = (level - 1) ~/ 100 + 1;
    final nextStart = section * 100 + 1;
    final target = nextStart > MapConfig.totalLevels ? 101 : nextStart;
    final profile = ref.read(profileProvider);
    ref
        .read(profileProvider.notifier)
        .commit(
          profile.copyWith(mapSeenLevel: target - 1, currentLevel: target),
        );
    await _flush();
    if (!mounted) return;
    await context.push(AppRoutes.levelsPath);
  }

  Future<void> _resetLucky() async {
    final profile = ref.read(profileProvider);
    final grants = profile.recentGrants
        .where((id) => !id.startsWith('lucky-'))
        .toList();
    ref
        .read(profileProvider.notifier)
        .commit(
          profile.copyWith(
            luckySpotsFound: const {},
            recentGrants: grants,
            mapSeenLevel: profile.currentLevel.clamp(1, MapConfig.totalLevels),
          ),
        );
    await _flush();
    if (mounted) setState(() => _message = 'Lucky spots reset');
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final lab = ref.watch(mapLabProvider);
    final reduceMotion = ref.watch(
      settingsProvider.select((s) => s.reduceMotion),
    );

    return GameScaffold(
      topBar: PageHeader(
        title: 'Map lab',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Material(
          color: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'level ${profile.currentLevel} · highest ${profile.highestCompleted}'
                ' · mapSeen ${profile.mapSeenLevel} · lucky '
                '${profile.luckySpotsFound.length}',
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 6),
              Text(
                'frames $_frames · build ${_buildMs.toStringAsFixed(1)} ms · '
                'raster ${_rasterMs.toStringAsFixed(1)} ms',
                key: const ValueKey<String>('map-lab-frames'),
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: TextField(
                        key: const ValueKey<String>('map-lab-level'),
                        controller: _level,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Level 1..10000',
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GameButton(
                    label: 'Jump',
                    size: GameButtonSize.small,
                    onPressed: _jump,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: GameButton(
                      label: 'Prev section',
                      size: GameButtonSize.small,
                      expand: true,
                      variant: GameButtonVariant.secondary,
                      onPressed: () => _stepSection(-1),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GameButton(
                      label: 'Next section',
                      size: GameButtonSize.small,
                      expand: true,
                      variant: GameButtonVariant.secondary,
                      onPressed: () => _stepSection(1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              GameButton(
                label: 'Complete level n',
                size: GameButtonSize.small,
                expand: true,
                onPressed: _complete,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: TextField(
                        key: const ValueKey<String>('map-lab-from'),
                        controller: _from,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'From level a',
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: TextField(
                        key: const ValueKey<String>('map-lab-to'),
                        controller: _to,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'To level b',
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GameButton(
                    label: 'Walk',
                    size: GameButtonSize.small,
                    onPressed: _playWalk,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              GameButton(
                label: 'Section unlock moment',
                size: GameButtonSize.small,
                expand: true,
                variant: GameButtonVariant.secondary,
                onPressed: _unlockMoment,
              ),
              const SizedBox(height: 6),
              GameButton(
                label: 'Reset lucky spots',
                size: GameButtonSize.small,
                expand: true,
                variant: GameButtonVariant.secondary,
                onPressed: _resetLucky,
              ),
              const SizedBox(height: 6),
              CheckboxListTile(
                key: const ValueKey<String>('map-lab-reduce-motion'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Reduce motion',
                  style: TextStyle(fontSize: 13),
                ),
                value: reduceMotion,
                onChanged: (v) {
                  ref
                      .read(settingsProvider.notifier)
                      .setReduceMotion(v ?? false);
                  ref.read(mapLabProvider.notifier).setReduceMotion(v ?? false);
                },
              ),
              CheckboxListTile(
                key: const ValueKey<String>('map-lab-geometry'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Show geometry debug',
                  style: TextStyle(fontSize: 13),
                ),
                value: lab.showGeometry,
                onChanged: (v) => ref
                    .read(mapLabProvider.notifier)
                    .setShowGeometry(v ?? false),
              ),
              if (_message.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(_message, style: const TextStyle(fontSize: 12)),
                ),
              const SizedBox(height: 10),
              const Text(
                '100 section themes',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 6),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 100,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  childAspectRatio: 0.86,
                ),
                itemBuilder: (context, index) {
                  final section = index + 1;
                  return Column(
                    key: ValueKey<String>('map-lab-theme-$section'),
                    children: [
                      Expanded(
                        child: CustomPaint(
                          painter: _ThemeThumbPainter(themeFor(section)),
                          child: const SizedBox.expand(),
                        ),
                      ),
                      Text('$section', style: const TextStyle(fontSize: 9)),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeThumbPainter extends CustomPainter {
  const _ThemeThumbPainter(this.theme);
  final SectionTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = theme.bgTop);
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.5, w, h * 0.5),
      Paint()..color = theme.bgBottom,
    );
    // Palette strip: path and accent colours.
    final sw = w / 3;
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.82, sw, h * 0.18),
      Paint()..color = theme.pathColor,
    );
    canvas.drawRect(
      Rect.fromLTWH(sw, h * 0.82, sw, h * 0.18),
      Paint()..color = theme.traveledColor,
    );
    canvas.drawRect(
      Rect.fromLTWH(sw * 2, h * 0.82, sw, h * 0.18),
      Paint()..color = theme.nodeCompleted,
    );
    // One flat decor sample.
    final c = Offset(w * 0.5, h * 0.42);
    final decor = theme.decorKinds.isEmpty
        ? DecorKind.flower
        : theme.decorKinds.first;
    final paint = Paint()..color = theme.decorColor;
    switch (decor) {
      case DecorKind.pine:
      case DecorKind.tree:
      case DecorKind.cactus:
        final path = Path()
          ..moveTo(c.dx, c.dy - h * 0.20)
          ..lineTo(c.dx + w * 0.18, c.dy + h * 0.16)
          ..lineTo(c.dx - w * 0.18, c.dy + h * 0.16)
          ..close();
        canvas.drawPath(path, paint);
      case DecorKind.cloud:
      case DecorKind.snowCap:
      case DecorKind.dune:
        canvas.drawOval(
          Rect.fromCenter(center: c, width: w * 0.42, height: h * 0.20),
          paint,
        );
      case DecorKind.crystal:
      case DecorKind.moon:
        canvas.drawCircle(c, w * 0.15, paint);
      default:
        canvas.drawCircle(c, w * 0.16, paint);
        canvas.drawCircle(
          Offset(c.dx, c.dy - h * 0.16),
          w * 0.08,
          Paint()..color = theme.decorAltColor,
        );
    }
  }

  @override
  bool shouldRepaint(_ThemeThumbPainter old) => old.theme != theme;
}
