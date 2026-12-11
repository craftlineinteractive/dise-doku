import 'package:disedoku/features/levels/domain/generator/level_generator.dart';

/// Prints the solution of generated levels, so a device run can be played by
/// tapping. Run with `dart run tool/level_dump.dart 1 2 3`.
void main(List<String> args) {
  const generator = LevelGenerator();
  final numbers = args.isEmpty
      ? [for (var n = 1; n <= 12; n++) n]
      : [for (final arg in args) int.parse(arg)];

  for (final number in numbers) {
    final level = generator.generate(number);
    // ignore: avoid_print
    // ignore: avoid_print
    print(
      'L $number ${level.rows} ${level.cols} '
      '${level.parMoves} ${level.moveLimit}',
    );
    final positions = level.solution.keys.toList()..sort();
    for (final position in positions) {
      // ignore: avoid_print
      print(
        'M ${position.row} ${position.col} '
        '${level.solutionValue(position)}',
      );
    }
  }
}
