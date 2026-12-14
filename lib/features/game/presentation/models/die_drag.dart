import 'package:flutter/widgets.dart';

import '../../domain/domain.dart';
import 'die_visual.dart';

/// The die a finger is carrying: its face, its size and where it came from.
///
/// One drag runs at a time. A tray die keeps its slot until it lands; a board
/// die leaves an empty well behind it while the drag runs.
class DieDrag {
  DieDrag({
    required this.value,
    required this.kind,
    required this.size,
    required this.position,
    this.from,
    this.trayIndex,
  });

  final int value;
  final DieKind kind;

  /// Side of the floating die, in pixels.
  final double size;

  /// The finger, in global coordinates.
  Offset position;

  /// Board cell the die came from, or null for a tray die.
  final Position? from;

  /// Tray slot the die came from, or null for a board die.
  final int? trayIndex;

  bool get fromBoard => from != null;
}
