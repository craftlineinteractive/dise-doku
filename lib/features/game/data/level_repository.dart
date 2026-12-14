import '../domain/domain.dart';
import 'sample_levels.dart';

/// The sections of the shipped game: one file per section, 100 levels each.
const int levelsPerSection = 100;
const int totalLevels = 10000;

/// Where a level comes from.
abstract interface class LevelRepository {
  /// Levels are numbered from 1.
  LevelDefinition levelFor(int number);

  /// How many levels the source can give.
  int get levelCount;
}

/// The result of asking a repository for a level.
sealed class LevelLookup {
  const LevelLookup();
}

/// The level was found.
final class LevelFound extends LevelLookup {
  const LevelFound(this.level);

  final LevelDefinition level;
}

/// The player finished the last level: there is nothing after it.
final class LevelsExhausted extends LevelLookup {
  const LevelsExhausted(this.requested);

  /// The number that was asked for, above [totalLevels].
  final int requested;
}

/// Cycles the five sample levels, so every level number is playable.
class SampleLevelRepository implements LevelRepository {
  const SampleLevelRepository([this.levels]);

  /// Overrides the bundled levels, for tests.
  final List<LevelDefinition>? levels;

  @override
  int get levelCount => totalLevels;

  @override
  LevelDefinition levelFor(int number) {
    final source = levels;
    if (source == null || source.isEmpty) return SampleLevels.forNumber(number);
    final index = (number - 1) % source.length;
    return source[index < 0 ? index + source.length : index];
  }
}
