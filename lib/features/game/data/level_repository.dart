import '../domain/domain.dart';
import 'sample_levels.dart';

/// Where a level comes from. The generator replaces the sample source later.
abstract interface class LevelRepository {
  /// Levels are numbered from 1.
  LevelDefinition levelFor(int number);
}

/// Cycles the five sample levels, so every level number is playable.
class SampleLevelRepository implements LevelRepository {
  const SampleLevelRepository([this.levels]);

  /// Overrides the bundled levels, for tests.
  final List<LevelDefinition>? levels;

  @override
  LevelDefinition levelFor(int number) {
    final source = levels;
    if (source == null || source.isEmpty) return SampleLevels.forNumber(number);
    final index = (number - 1) % source.length;
    return source[index < 0 ? index + source.length : index];
  }
}
