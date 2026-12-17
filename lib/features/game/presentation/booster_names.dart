import '../../profile/domain/booster_kind.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/models/action_result.dart';

/// The translated name of a booster.
String boosterName(AppLocalizations l10n, BoosterKind kind) => switch (kind) {
  BoosterKind.hint => l10n.boosterHint,
  BoosterKind.undo => l10n.boosterUndo,
  BoosterKind.clearDecoys => l10n.boosterClearDecoys,
  BoosterKind.reveal => l10n.boosterReveal,
};

/// The translated reason a move was refused, or null when nothing is said.
String? rejectionText(AppLocalizations l10n, RejectReason? reason) =>
    switch (reason) {
      RejectReason.lockedCell || RejectReason.lockedDie => l10n.rejectLocked,
      RejectReason.hintDie => l10n.rejectHintDie,
      RejectReason.noDiceLeft => l10n.rejectNoDice,
      RejectReason.outOfMoves => l10n.rejectNoMoves,
      RejectReason.nothingToUndo => l10n.rejectNothingToUndo,
      RejectReason.noDecoys => l10n.rejectNoDecoys,
      RejectReason.nothingHidden => l10n.rejectAllCluesVisible,
      RejectReason.noHintAvailable => l10n.rejectNoHint,
      RejectReason.outOfBounds ||
      RejectReason.hole ||
      RejectReason.occupied ||
      RejectReason.emptyCell ||
      RejectReason.sameCell ||
      RejectReason.gameOver ||
      RejectReason.unknownClue ||
      RejectReason.cannotAddMoves ||
      null => null,
    };
