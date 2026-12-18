import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/routing/app_navigation.dart';
import '../../../core/time/clock_provider.dart';
import '../../../shared_widgets/dialogs/no_hearts_dialog.dart';
import '../../hearts/application/hearts_controller.dart';
import '../../hearts/domain/heart_rules.dart';
import '../data/in_progress_store.dart';

/// The one start gate for a level: Home PLAY and the map Play button both use
/// it. A saved game in progress on the same level resumes without a heart.
/// Otherwise levels 1 to 10 start always, and 11+ need one heart or unlimited
/// hearts. No heart opens NoHeartsDialog instead.
Future<void> startLevelWithHeartGate({
  required BuildContext context,
  required WidgetRef ref,
  required int level,
}) async {
  final hearts = ref.read(heartsProvider.notifier);
  final now = ref.read(clockProvider).now().toUtc();
  final synced = hearts.sync();
  var allowed = HeartRules.canStartLevel(synced, level, now);
  if (!allowed) {
    final saved = await ref.read(inProgressStoreProvider).load();
    if (!context.mounted) return;
    allowed = saved != null && saved.level == level && !saved.game.isOver;
  }
  if (allowed) {
    if (context.mounted) context.openLevel(level);
    return;
  }
  await showNoHeartsDialog(
    context,
    level: level,
    onStart: () {
      if (context.mounted) context.openLevel(level);
    },
  );
}
