import 'package:disedoku/features/game/presentation/painters/die_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every face has unique pips inside the face bounds', () {
    for (var value = 1; value <= 6; value++) {
      final pips = DiePips.positions(value);

      expect(pips, hasLength(value), reason: 'face $value pip count');
      expect(
        pips.toSet(),
        hasLength(value),
        reason: 'face $value has duplicate pip positions',
      );

      for (final pip in pips) {
        expect(pip.dx, inInclusiveRange(0.1, 0.9));
        expect(pip.dy, inInclusiveRange(0.1, 0.9));
      }
    }
  });

  test('face 1 is the centre pip only', () {
    expect(DiePips.positions(1), [const Offset(0.5, 0.5)]);
  });
}
