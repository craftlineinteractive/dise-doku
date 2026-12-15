import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/game_economy_config.dart';
import '../../core/time/clock_provider.dart';
import '../../features/game/data/in_progress_store.dart';
import '../../features/hearts/application/hearts_controller.dart';
import '../../features/hearts/domain/heart_state.dart';
import '../../features/profile/application/economy_service.dart';
import '../../features/profile/application/profile_controller.dart';
import '../../shared_widgets/buttons/game_button.dart';
import '../../shared_widgets/layout/game_scaffold.dart';
import '../../shared_widgets/layout/page_header.dart';

/// Debug-only save data lab: edit the real profile and preview refills.
/// Reach it at `/dev/save-lab` (kDebugMode only).
class SaveLabPage extends ConsumerStatefulWidget {
  const SaveLabPage({super.key});

  @override
  ConsumerState<SaveLabPage> createState() => _SaveLabPageState();
}

class _SaveLabPageState extends ConsumerState<SaveLabPage> {
  final TextEditingController _level = TextEditingController(text: '1');

  @override
  void dispose() {
    _level.dispose();
    super.dispose();
  }

  DateTime get _now => ref.read(clockProvider).now().toUtc();

  Future<void> _flush() async => ref.read(profileProvider.notifier).flush();

  Future<void> _addCoins() async {
    ref.read(economyServiceProvider).earnCoins(100);
    await _flush();
  }

  Future<void> _setHearts(int count) async {
    final now = _now;
    final profile = ref.read(profileProvider);
    final next = count >= GameEconomyConfig.maxHearts
        ? null
        : now.millisecondsSinceEpoch +
              GameEconomyConfig.heartRefillInterval.inMilliseconds;
    ref
        .read(profileProvider.notifier)
        .commit(
          profile.copyWith(
            hearts: HeartState(
              count: count,
              nextRefillAtUtc: next,
              lastSeenUtc: now.millisecondsSinceEpoch,
            ),
          ),
        );
    await _flush();
  }

  /// Moves lastSeen back 31 minutes so the next sync grants one heart: the
  /// timer was due one minute ago, so exactly one 30 minute interval is due.
  Future<void> _rewindLastSeen() async {
    final now = _now;
    final nowMs = now.millisecondsSinceEpoch;
    final interval = GameEconomyConfig.heartRefillInterval.inMilliseconds;
    final lastSeen = nowMs - 31 * 60 * 1000;
    final hearts = ref.read(profileProvider).hearts;
    final nextRefill = hearts.count >= GameEconomyConfig.maxHearts
        ? null
        : lastSeen + interval;
    ref
        .read(profileProvider.notifier)
        .commit(
          ref
              .read(profileProvider)
              .copyWith(
                hearts: hearts.copyWith(
                  nextRefillAtUtc: nextRefill,
                  lastSeenUtc: lastSeen,
                ),
              ),
        );
    ref.read(heartsProvider.notifier).sync();
    await _flush();
  }

  Future<void> _makeDailyClaimable() async {
    final profile = ref.read(profileProvider);
    ref
        .read(profileProvider.notifier)
        .commit(
          profile.copyWith(
            lastClaimLocalDate: null,
            lastClaimUtcMillis: null,
            streakDay: 0,
          ),
        );
    await _flush();
  }

  Future<void> _jumpToLevel() async {
    final level = (int.tryParse(_level.text.trim()) ?? 1).clamp(1, 10000);
    final profile = ref.read(profileProvider);
    ref
        .read(profileProvider.notifier)
        .commit(profile.copyWith(currentLevel: level));
    await ref.read(inProgressStoreProvider).delete();
    await _flush();
  }

  Future<void> _reset() async {
    await ref.read(profileProvider.notifier).resetProgress();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final now = _now;
    final hearts = profile.hearts;
    final remaining = hearts.count >= GameEconomyConfig.maxHearts
        ? null
        : hearts.nextRefillAtUtc == null
        ? null
        : Duration(
            milliseconds: hearts.nextRefillAtUtc! - now.millisecondsSinceEpoch,
          );
    final formatted = remaining == null
        ? '-'
        : '${remaining.inMinutes}:${(remaining.inSeconds % 60).toString().padLeft(2, '0')}';

    return GameScaffold(
      topBar: PageHeader(
        title: 'Save data lab',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'coins ${profile.coins} · hearts ${hearts.count}/'
              '${GameEconomyConfig.maxHearts} · next $formatted · '
              'level ${profile.currentLevel} · chests pending '
              '${profile.pendingChests}/${profile.chestsOpened} · '
              'daily ${profile.lastClaimLocalDate ?? 'never'} '
              'day ${profile.streakDay}',
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            GameButton(
              label: '+100 coins',
              size: GameButtonSize.small,
              expand: true,
              onPressed: _addCoins,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: GameButton(
                    label: 'Hearts 0',
                    size: GameButtonSize.small,
                    expand: true,
                    onPressed: () => _setHearts(0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GameButton(
                    label: 'Hearts 3',
                    size: GameButtonSize.small,
                    expand: true,
                    onPressed: () => _setHearts(3),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GameButton(
                    label: 'Hearts 5',
                    size: GameButtonSize.small,
                    expand: true,
                    onPressed: () => _setHearts(5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GameButton(
              label: 'Last seen -31 min (refill 1)',
              size: GameButtonSize.small,
              expand: true,
              onPressed: _rewindLastSeen,
            ),
            const SizedBox(height: 8),
            GameButton(
              label: 'Daily reward claimable',
              size: GameButtonSize.small,
              expand: true,
              onPressed: _makeDailyClaimable,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: TextField(
                      key: const ValueKey('save-lab-level'),
                      controller: _level,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Level N',
                        isDense: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GameButton(
                  label: 'Jump to level',
                  size: GameButtonSize.small,
                  onPressed: _jumpToLevel,
                ),
              ],
            ),
            const SizedBox(height: 8),
            GameButton(
              label: 'Reset profile',
              size: GameButtonSize.small,
              variant: GameButtonVariant.danger,
              expand: true,
              onPressed: _reset,
            ),
            const SizedBox(height: 12),
            const Text(
              'profile.json',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 4),
            SelectableText(
              const JsonEncoder.withIndent('  ').convert(profile.toJson()),
              style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }
}
