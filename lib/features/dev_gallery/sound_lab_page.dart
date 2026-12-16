import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_config.dart';
import '../../core/audio/audio_providers.dart';
import '../../core/audio/jingle.dart';
import '../../core/audio/music_track.dart';
import '../../core/audio/sfx.dart';
import '../../core/audio/sfx_choices.dart';
import '../../core/audio/sound_player.dart';
import '../../features/settings/application/settings_controller.dart';
import '../../shared_widgets/buttons/game_button.dart';
import '../../shared_widgets/controls/game_switch.dart';
import '../../shared_widgets/layout/game_scaffold.dart';
import '../../shared_widgets/layout/page_header.dart';

/// Debug-only audio lab: audition every SFX variant, jingles and music, toggle
/// settings and degraded mode, and copy the chosen `sfx_choices.dart` lines.
/// Reach it at `/dev/sound-lab` (kDebugMode only).
class SoundLabPage extends ConsumerStatefulWidget {
  const SoundLabPage({super.key});

  @override
  ConsumerState<SoundLabPage> createState() => _SoundLabPageState();
}

class _SoundLabPageState extends ConsumerState<SoundLabPage> {
  static const List<MusicTrack> _tracks = MusicTrack.values;
  static const Duration _jumpBeforeEnd = Duration(seconds: 2);
  static const TextStyle _label = TextStyle(fontSize: 13, color: Colors.black87);

  final Map<Sfx, SfxVariant> _picked = Map.of(sfxChoices);
  final Map<String, int> _bytes = {};
  final Map<String, Duration?> _durations = {};
  SoundPlayer? _preview;
  String? _error;
  int _trackIndex = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSizes());
  }

  @override
  void dispose() {
    final preview = _preview;
    _preview = null;
    if (preview != null) unawaited(preview.dispose().catchError((_) {}));
    super.dispose();
  }

  Future<void> _loadSizes() async {
    final sizes = <String, int>{};
    for (final sfx in Sfx.values) {
      for (final variant in SfxVariant.values) {
        final path = pathForVariant(sfx, variant);
        try {
          final data = await rootBundle.load(path);
          sizes[path] = data.lengthInBytes;
        } catch (_) {
          // A missing size is shown as unknown; playback reports the error.
        }
      }
    }
    if (!mounted) return;
    setState(() => _bytes.addAll(sizes));
  }

  Future<void> _playPath(String path) async {
    try {
      final player = _preview ??= ref
          .read(soundPlayerFactoryProvider)
          .create(kind: SoundPlayerKind.sfx);
      await player.stop();
      await player.setSource(path);
      await player.play(volume: AudioConfig.sfxVolume);
      Duration? duration;
      try {
        duration = await player.getDuration();
      } catch (_) {
        duration = null;
      }
      if (!mounted) return;
      setState(() {
        _durations[path] = duration;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Play failed: $error');
    }
  }

  void _setTrack(int index) {
    setState(() => _trackIndex = index % _tracks.length);
    ref.read(audioServiceProvider).setScreenMusic(_tracks[_trackIndex]);
  }

  String _choicesText() {
    final buffer = StringBuffer('const Map<Sfx, SfxVariant> sfxChoices = {\n');
    for (final sfx in Sfx.values) {
      final variant = _picked[sfx] ?? SfxVariant.main;
      buffer.writeln('  Sfx.${sfx.name}: SfxVariant.${variant.name},');
    }
    buffer.write('};');
    return buffer.toString();
  }

  String _sizeLabel(String path) {
    final bytes = _bytes[path];
    if (bytes == null) return '';
    return ' ${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  String _durationLabel(String path) {
    if (!_durations.containsKey(path)) return '';
    final duration = _durations[path];
    return duration == null
        ? 'duration: not reported'
        : 'duration: ${duration.inMilliseconds} ms';
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
    ),
  );

  Widget _switchRow(
    String label,
    bool value,
    ValueChanged<bool> onChanged, {
    Key? key,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(label, style: _label)),
        GameSwitch(key: key, value: value, onChanged: onChanged, label: label),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final audio = ref.watch(audioServiceProvider);
    final settingsController = ref.read(settingsProvider.notifier);
    final durations = audio.jingleDurations;

    return GameScaffold(
      topBar: PageHeader(
        title: 'Sound lab',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          _switchRow(
            'Music',
            settings.music,
            settingsController.setMusic,
            key: const ValueKey('sound-lab-music-switch'),
          ),
          _switchRow(
            'SFX',
            settings.sfx,
            settingsController.setSfx,
            key: const ValueKey('sound-lab-sfx-switch'),
          ),
          _switchRow(
            'Simulate degraded',
            audio.degraded,
            (value) {
              ref.read(audioServiceProvider).simulateDegraded(value);
              setState(() {});
            },
            key: const ValueKey('sound-lab-degraded-switch'),
          ),
          Text('degraded: ${audio.degraded}', style: _label),
          if (_error != null)
            Text(_error!, style: const TextStyle(fontSize: 12, color: Colors.red)),
          _heading('Music'),
          Text('next: ${_tracks[_trackIndex].name}', style: _label),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              GameButton(
                key: const ValueKey('sound-lab-music-play'),
                label: 'Play',
                size: GameButtonSize.small,
                onPressed: () => _setTrack(_trackIndex),
              ),
              GameButton(
                key: const ValueKey('sound-lab-music-next'),
                label: 'Next track',
                size: GameButtonSize.small,
                variant: GameButtonVariant.secondary,
                onPressed: () => _setTrack(_trackIndex + 1),
              ),
              GameButton(
                key: const ValueKey('sound-lab-music-stop'),
                label: 'Stop',
                size: GameButtonSize.small,
                variant: GameButtonVariant.secondary,
                onPressed: () =>
                    ref.read(audioServiceProvider).setScreenMusic(null),
              ),
              GameButton(
                key: const ValueKey('sound-lab-music-jump'),
                label: 'Jump 2s before end',
                size: GameButtonSize.small,
                variant: GameButtonVariant.secondary,
                onPressed: () =>
                    ref.read(audioServiceProvider).jumpMusicNearEnd(
                      _jumpBeforeEnd,
                    ),
              ),
            ],
          ),
          Text(
            'Loop gap: press Jump 2s before end and listen across the loop.',
            style: _label,
          ),
          _heading('Jingles'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final jingle in Jingle.values)
                GameButton(
                  key: ValueKey('sound-lab-jingle-${jingle.name}'),
                  label: jingle.name,
                  size: GameButtonSize.small,
                  onPressed: () =>
                      ref.read(audioServiceProvider).playJingle(jingle),
                ),
            ],
          ),
          Text(
            durations.entries
                .map(
                  (e) =>
                      '${e.key.name}: ${e.value == null ? '-' : '${e.value!.inMilliseconds} ms'}',
                )
                .join(' · '),
            style: _label,
          ),
          _heading('SFX variants (tap to audition and pick)'),
          for (final sfx in Sfx.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sfx.${sfx.name} · picked ${_picked[sfx]!.name}',
                    style: _label,
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final variant in SfxVariant.values)
                        Builder(
                          builder: (context) {
                            final path = pathForVariant(sfx, variant);
                            return GameButton(
                              key: ValueKey(
                                'sound-lab-sfx-${sfx.name}-${variant.name}',
                              ),
                              label: '${variant.name}${_sizeLabel(path)}',
                              size: GameButtonSize.small,
                              variant: _picked[sfx] == variant
                                  ? GameButtonVariant.primary
                                  : GameButtonVariant.secondary,
                              onPressed: () {
                                setState(() => _picked[sfx] = variant);
                                unawaited(_playPath(path));
                              },
                            );
                          },
                        ),
                    ],
                  ),
                  if (_picked[sfx] != null &&
                      _durationLabel(pathForVariant(sfx, _picked[sfx]!)) !=
                          '')
                    Text(
                      _durationLabel(pathForVariant(sfx, _picked[sfx]!)),
                      style: _label,
                    ),
                ],
              ),
            ),
          _heading('sfx_choices.dart lines (copy and paste)'),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(8),
            child: SelectableText(
              _choicesText(),
              key: const ValueKey('sound-lab-choices'),
              style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
            ),
          ),
          ],
        ),
      ),
    );
  }
}
