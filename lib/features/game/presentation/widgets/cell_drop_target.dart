import 'package:flutter/widgets.dart';

/// Extension point for real drag-and-drop.
///
/// The cell, dice and tray already emit the events a drag layer needs. When
/// the drag engine lands, wrap the cell child in a `DragTarget` here — the
/// board layout stays unchanged, because this widget currently just forwards
/// its child.
class CellDropTarget extends StatelessWidget {
  const CellDropTarget({
    super.key,
    required this.row,
    required this.col,
    required this.child,
    this.onDieDropped,
  });

  final int row;
  final int col;
  final Widget child;

  /// Reserved for the drag layer; unused today.
  final void Function(int value)? onDieDropped;

  @override
  Widget build(BuildContext context) => child;
}
