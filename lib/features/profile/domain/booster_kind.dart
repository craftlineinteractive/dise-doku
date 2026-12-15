/// The four in-game boosters.
///
/// Hint is presentation only: its inventory is retired. The profile stores
/// undo, clearDecoys and reveal.
enum BoosterKind { hint, undo, clearDecoys, reveal }

extension BoosterKindLabel on BoosterKind {
  String get label => switch (this) {
        BoosterKind.hint => 'Hint',
        BoosterKind.undo => 'Undo',
        BoosterKind.clearDecoys => 'Clear',
        BoosterKind.reveal => 'Reveal',
      };
}
