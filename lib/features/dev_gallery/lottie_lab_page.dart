import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart' show LottieComposition;

import '../../features/settings/application/settings_controller.dart';
import '../../shared_widgets/buttons/game_button.dart';
import '../../shared_widgets/controls/game_switch.dart';
import '../../shared_widgets/layout/game_scaffold.dart';
import '../../shared_widgets/layout/page_header.dart';
import '../../shared_widgets/lottie/lottie_cache.dart';
import '../../shared_widgets/lottie/lottie_policy.dart';
import '../../shared_widgets/lottie/lottie_role.dart';
import 'lottie_lab_preview.dart';

/// Debug-only Lottie lab: every role with its status, metadata, a preview,
/// Play, Loop, a frame scrub slider, force fallback, reduce motion, background
/// toggle and a live count of playing animations. `/dev/lottie-lab`.
class LottieLabPage extends ConsumerStatefulWidget {
  const LottieLabPage({super.key});

  @override
  ConsumerState<LottieLabPage> createState() => _LottieLabPageState();
}

const TextStyle _labLabel = TextStyle(fontSize: 13, color: Colors.black87);

class _LottieLabPageState extends ConsumerState<LottieLabPage> {
  final Map<LottieRole, LottieComposition?> _comps = {};
  final Map<LottieRole, int?> _sizes = {};
  bool _ready = false;
  bool _forceFallback = false;
  LabBackground _bg = LabBackground.checker;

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
                for (final bg in LabBackground.values)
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
                    LottieLabPreview(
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

