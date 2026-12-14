// Renders the well and the die lift at reference pixel scale and writes the
// side-by-side images used to check the look. Run it with:
//   flutter test tool/lift_visual_check.dart
//
// It is a tool, not part of the test suite (the file does not live in test/).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:disedoku/core/theme/app_game_colors.dart';
import 'package:disedoku/features/game/presentation/models/board_visual.dart';
import 'package:disedoku/features/game/presentation/models/die_visual.dart';
import 'package:disedoku/features/game/presentation/models/tray_visual.dart';
import 'package:disedoku/features/game/presentation/widgets/board_cell.dart';
import 'package:disedoku/features/game/presentation/widgets/dice_tray.dart';
import 'package:disedoku/features/game/presentation/widgets/dice_widget.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/ui/ui_test_helpers.dart';

const _boardRef = 'docs/reference/ref_board_wells.webp';
const _trayRef = 'docs/reference/ref_tray_lift.webp';
const _scale = 1.0;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('write the well and lift comparison images', (tester) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = _scale;
    addTearDown(tester.view.reset);

    final wellRef = await tester.runAsync(() => _load(_boardRef));
    final trayRef = await tester.runAsync(() => _load(_trayRef));
    if (wellRef == null || trayRef == null) return;

    // The reference images are webp; save PNG copies for the docs.
    await tester.runAsync(() async {
      _writePng(
        'docs/reference/ref_board_wells.png',
        await wellRef.toByteData(),
      );
      _writePng(
        'docs/reference/ref_tray_lift.png',
        await trayRef.toByteData(),
      );
    });

    final wellShot = await _render(
      tester,
      const _WellSample(),
      key: const ValueKey('wells'),
      measure: true,
    );
    final trayShot = await _render(
      tester,
      const _TraySample(),
      key: const ValueKey('tray'),
    );

    await tester.runAsync(() async {
      await _compose('docs/reference/compare_wells.png', wellRef, wellShot);
      await _compose(
        'docs/reference/compare_tray_lift.png',
        trayRef,
        trayShot,
      );
    });
    // ignore: avoid_print
    print('wrote docs/reference/compare_wells.png and compare_tray_lift.png');
  });
}

class _WellSample extends StatelessWidget {
  const _WellSample();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: GameColors.boardPanel,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            _CellSample(row: 0, col: 0),
            SizedBox(width: 8),
            _CellSample(row: 0, col: 0, value: 3),
            SizedBox(width: 8),
            _CellSample(row: 0, col: 0, value: 3, locked: true),
            SizedBox(width: 8),
            _CellSample(row: 0, col: 0),
          ],
        ),
      ),
    );
  }
}

class _CellSample extends StatelessWidget {
  const _CellSample({
    required this.row,
    required this.col,
    this.value,
    this.locked = false,
  });

  final int row;
  final int col;
  final int? value;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return BoardCell(
      cell: BoardCellVisual(
        row: row,
        col: col,
        die: value == null
            ? null
            : DieVisual(
                value: value!,
                kind: locked ? DieKind.locked : DieKind.normal,
              ),
      ),
      size: 66,
    );
  }
}

class _TraySample extends StatelessWidget {
  const _TraySample();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: GameColors.screenFlat,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          width: 520,
          child: DiceTray(
            tray: const TrayVisual(
              slots: [
                TraySlotVisual(value: 2, count: 1),
                TraySlotVisual(value: 3, count: 1),
                TraySlotVisual(value: 4, count: 1),
              ],
            ),
            slotSize: 124,
            selectedIndex: 1,
          ),
        ),
      ),
    );
  }
}

Future<ui.Image?> _load(String path) async {
  final file = File(path);
  if (!file.existsSync()) return null;
  final codec = await ui.instantiateImageCodec(await file.readAsBytes());
  final frame = await codec.getNextFrame();
  return frame.image;
}

Future<ui.Image> _render(
  WidgetTester tester,
  Widget child, {
  required Key key,
  bool measure = false,
}) async {
  final boundaryKey = GlobalKey();
  await tester.pumpWidget(
    testApp(
      Center(
        child: RepaintBoundary(
          key: boundaryKey,
          child: KeyedSubtree(key: key, child: child),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));

  if (measure) {
    // ignore: avoid_print
    print(
      'sample $key: cell=${tester.getSize(find.byType(BoardCell).first)} '
      'die=${tester.getSize(find.byType(DiceWidget).first)}',
    );
  }

  final boundary = boundaryKey.currentContext!.findRenderObject()!
      as RenderRepaintBoundary;
  final image = await tester.runAsync(
    () => boundary.toImage(pixelRatio: _scale),
  );
  return image!;
}

void _writePng(String path, ByteData? data) {
  if (data == null) return;
  File(path).writeAsBytesSync(data.buffer.asUint8List());
}

Future<void> _compose(String path, ui.Image left, ui.Image right) async {
  final gap = 16.0;
  final width = (left.width + gap + right.width).toDouble();
  final height = (left.height > right.height ? left.height : right.height).toDouble();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width, height),
    Paint()..color = const Color(0xFFFFFFFF),
  );
  canvas.drawImage(left, Offset.zero, Paint());
  canvas.drawImage(
    right,
    Offset(left.width + gap, (height - right.height) / 2),
    Paint(),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width.ceil(), height.ceil());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  _writePng(path, data);
}
