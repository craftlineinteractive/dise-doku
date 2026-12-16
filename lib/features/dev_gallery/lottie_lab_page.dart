import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart' hide LottieCache;

import '../../core/theme/app_spacing.dart';
import '../../features/settings/application/settings_controller.dart';
import '../../shared_widgets/buttons/game_button.dart';
import '../../shared_widgets/controls/game_switch.dart';
import '../../shared_widgets/layout/game_scaffold.dart';
import '../../shared_widgets/layout/page_header.dart';
import '../../shared_widgets/lottie/lottie_cache.dart';
import '../../shared_widgets/lottie/lottie_policy.dart';
import '../../shared_widgets/lottie/lottie_role.dart';

/// Debug-only Lottie lab: every role with its status, metadata, a preview,
/// Play, Loop, a frame scrub slider, force fallback, reduce motion, background
/// toggle and a live count of playing animations. `/dev/lottie-lab`.
class LottieLabPage extends ConsumerStatefulWidget {
  const LottieLabPage({super.key});

  @override
  ConsumerState<LottieLabPage> createState() => _LottieLabPageState();
}

enum _LabBg { checker, dark, light }

const TextStyle _labLabel = TextStyle(fontSize: 13, color: Colors.black87);

class _LottieLabPageState extends ConsumerState<LottieLabPage> {
  final Map<LottieRole, LottieComposition?> _comps = {};
  final Map<LottieRole, int?> _sizes = {};
  bool _ready = false;
  bool _forceFallback = false;
  _LabBg _bg = _LabBg.checker;

  @override
  void initState() {
    super.initState();
    _forceFallback = ref.read(forceLottieFallbackProvider);
    unawaited(_loadMeta());
  }

  Future<void> _loadMeta() async {
    final cache = ref.read(lottieCacheProvider);
    final comps = <LottieRole, LottieComposition?>{};
    final sizes = <LottieRole, int?>{};
    for (final role in LottieRole.values) {
      try {
        final data = await rootBundle.load(role.assetPath);
        sizes[role] = data.lengthInBytes;
      } catch (_) {
        sizes[role] = null;
      }
      comps[role] = await cache.composition(role);
    }
    if (!mounted) return;
    setState(() {
      _comps.addAll(comps);
      _sizes.addAll(sizes);
      _ready = true;
    });
  }

  String _statusText(LottieRole role) {
    if (!_ready) return 'loading…';
    return _comps[role] != null ? 'shipped file' : 'fallback in use';
  }

  String _infoText(LottieRole role) {
    final size = _sizes[role];
    final comp = _comps[role];
    final sizeText = size == null ? '—' : '${(size / 1024).toStringAsFixed(1)} KB';
    final durText = comp == null ? '—' : '${comp.duration.inMilliseconds} ms';
    final fpsText = comp == null ? '—' : comp.frameRate.toStringAsFixed(1);
    return 'size: $sizeText · duration: $durText · fps: $fpsText';
  }

  Widget _switchRow(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
    Key key,
  ) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(child: Text(label, style: _labLabel)),
            GameSwitch(key: key, value: value, onChanged: onChanged, label: label),
          ],
        ),
      );


  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final reduceMotion = settings.reduceMotion;
    final policy = ref.read(lottiePolicyProvider);
    final settingsController = ref.read(settingsProvider.notifier);

    return GameScaffold(
      topBar: PageHeader(
        title: 'Lottie lab',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _switchRow(
              'Force fallback',
              _forceFallback,
              (v) => setState(() => _forceFallback = v),
              const ValueKey('lottie-lab-force-fallback'),
            ),
            _switchRow(
              'Reduce motion',
              reduceMotion,
              settingsController.setReduceMotion,
              const ValueKey('lottie-lab-reduce-motion'),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final bg in _LabBg.values)
                  GameButton(
                    key: ValueKey('lottie-lab-bg-${bg.name}'),
                    label: bg.name,
                    size: GameButtonSize.small,
                    variant: _bg == bg
                        ? GameButtonVariant.primary
                        : GameButtonVariant.secondary,
                    onPressed: () => setState(() => _bg = bg),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            ValueListenableBuilder<int>(
              valueListenable: policy.activeListenable,
              builder: (context, count, _) => Text(
                'Playing now: $count / $kMaxConcurrentLottie',
                key: const ValueKey('lottie-lab-active'),
                style: _labLabel.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            for (final role in LottieRole.values)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(8),
                color: Colors.white70,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(role.label, style: _labLabel.copyWith(fontWeight: FontWeight.bold)),
                    Text(_statusText(role), key: ValueKey('lottie-lab-status-${role.label}'), style: _labLabel),
                    Text(_infoText(role), key: ValueKey('lottie-lab-info-${role.label}'), style: _labLabel),
                    Text(
                      'mode: ${role.mode.name}'
                      '${role.maxDurationMs != null ? ' · cap ${role.maxDurationMs} ms' : ''}',
                      style: _labLabel,
                    ),
                    const SizedBox(height: 6),
                    _RolePreview(
                      role: role,
                      composition: _comps[role],
                      forceFallback: _forceFallback,
                      reduceMotion: reduceMotion,
                      bg: _bg,
                    ),
                  ],
                ),
              ),
            const Text(
              'Scrub stops playback and sets the controller value frame by frame. '
              'The 2-slot limit is shared with the previews.',
              style: _labLabel,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _RolePreview extends ConsumerStatefulWidget {
  const _RolePreview({
    required this.role,
    required this.composition,
    required this.forceFallback,
    required this.reduceMotion,
    required this.bg,
  });

  final LottieRole role;
  final LottieComposition? composition;
  final bool forceFallback;
  final bool reduceMotion;
  final _LabBg bg;

  @override
  ConsumerState<_RolePreview> createState() => _RolePreviewState();
}

class _RolePreviewState extends ConsumerState<_RolePreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final LottiePolicy _policy;
  bool _playing = false;
  bool _holding = false;
  bool _loop = false;

  @override
  void initState() {
    super.initState();
    _loop = widget.role.isLoop;
    _policy = ref.read(lottiePolicyProvider);
    _controller = AnimationController(
      vsync: this,
      duration: _durationFor(widget.role, widget.composition),
    )..addStatusListener(_onStatus);
  }

  static Duration _durationFor(LottieRole role, LottieComposition? comp) {
    var d = comp?.duration ?? const Duration(milliseconds: 1);
    final cap = role.maxDurationMs;
    if (cap != null && d > Duration(milliseconds: cap)) {
      d = Duration(milliseconds: cap);
    }
    return d <= Duration.zero ? const Duration(milliseconds: 1) : d;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _holding) {
      _release();
      if (mounted) setState(() => _playing = false);
    }
  }

  void _release() {
    if (!_holding) return;
    _holding = false;
    _policy.release();
  }

  bool get _hidden =>
      widget.composition == null || widget.forceFallback || widget.reduceMotion;

  void _stop() {
    _controller.stop();
    _release();
    if (mounted) setState(() => _playing = false);
  }

  void _toggle() {
    if (_playing) {
      _stop();
      return;
    }
    if (_hidden) return;
    if (!_policy.acquire()) return;
    _holding = true;
    setState(() => _playing = true);
    if (_loop) {
      _controller.repeat();
    } else {
      if (_controller.value >= 1) _controller.value = 0;
      _controller.forward();
    }
  }

  void _scrub(double value) {
    _controller.stop();
    _release();
    _controller.value = value.clamp(0.0, 1.0);
    if (mounted) setState(() => _playing = false);
  }

  @override
  void didUpdateWidget(covariant _RolePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role != widget.role || oldWidget.composition != widget.composition) {
      _controller.duration = _durationFor(widget.role, widget.composition);
      _loop = widget.role.isLoop;
      if (_playing) _stop();
    } else if (_hidden && _playing) {
      _stop();
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _release();
    _controller.dispose();
    super.dispose();
  }

  Widget _background(Widget child) {
    final decoration = switch (widget.bg) {
      _LabBg.dark => BoxDecoration(color: Colors.black87),
      _LabBg.light => BoxDecoration(color: Colors.white),
      _LabBg.checker => BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black26),
        ),
    };
    return Container(
      width: 124,
      height: 124,
      decoration: decoration,
      child: Stack(
        children: [
          if (widget.bg == _LabBg.checker)
            const Positioned.fill(
              child: CustomPaint(painter: _CheckerPainter()),
            ),
          Center(child: child),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final comp = widget.composition;
    final Widget preview;
    if (comp == null || widget.forceFallback) {
      preview = const SizedBox(
        key: ValueKey('lottie-lab-fallback-preview'),
        width: 100,
        height: 100,
        child: Center(child: Text('fallback', style: TextStyle(color: Colors.black54))),
      );
    } else if (widget.reduceMotion) {
      preview = RawLottie(
        composition: comp,
        progress: widget.role.isLoop ? 0.0 : 1.0,
        width: 110,
        height: 110,
      );
    } else {
      preview = Lottie(
        composition: comp,
        controller: _controller,
        frameRate: FrameRate.composition,
        width: 110,
        height: 110,
        addRepaintBoundary: false,
      );
    }

    final frames = math.max(1, comp == null ? 1 : comp.durationFrames.round());
    final label = widget.role.label;
    final canPlay = !_hidden && (comp != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _background(preview),
        const SizedBox(height: 6),
        Row(
          children: [
            GameButton(
              key: ValueKey('lottie-lab-play-$label'),
              label: _playing ? 'Pause' : 'Play',
              size: GameButtonSize.small,
              onPressed: canPlay || _playing ? _toggle : null,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text('Loop', style: _labLabel)),
            GameSwitch(
              key: ValueKey('lottie-lab-loop-$label'),
              value: _loop,
              onChanged: (v) => setState(() => _loop = v),
              label: 'Loop $label',
            ),
          ],
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Material(
            color: Colors.transparent,
            child: Slider(
              key: ValueKey('lottie-lab-slider-$label'),
              value: _controller.value.clamp(0.0, 1.0),
              divisions: frames.clamp(1, 240),
              onChanged: widget.reduceMotion || comp == null ? null : _scrub,
            ),
          ),
        ),
      ],
    );
  }
}

class _CheckerPainter extends CustomPainter {
  const _CheckerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 12.0;
    final dark = Paint()..color = const Color(0xFFD9D9D9);
    for (var y = 0; y * cell < size.height; y++) {
      for (var x = 0; x * cell < size.width; x++) {
        if ((x + y).isEven) continue;
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell, cell),
          dark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CheckerPainter old) => false;
}
