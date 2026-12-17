import 'package:flutter/widgets.dart';

import '../../core/purchases/purchase_models.dart';
import '../../l10n/locale_override.dart';
import '../feedback/game_toast.dart';

/// One toast for the result of a Restore purchases call, shared by Shop and
/// Settings.
Future<void> showRestoreResultToast(
  BuildContext context,
  RestoreResult result, {
  required int count,
}) {
  final l10n = context.l10n;
  return switch (result) {
    RestoreResult.restored => showGameToast(
      context,
      l10n.shopRestoreDone(count.toString()),
      tone: GameToastTone.success,
    ),
    RestoreResult.nothing => showGameToast(
      context,
      l10n.shopRestoreNothing,
      tone: GameToastTone.info,
    ),
    RestoreResult.unavailable => showGameToast(
      context,
      l10n.shopStoreUnavailable,
      tone: GameToastTone.error,
    ),
    RestoreResult.failed => showGameToast(
      context,
      l10n.shopRestoreFailed,
      tone: GameToastTone.error,
    ),
  };
}
