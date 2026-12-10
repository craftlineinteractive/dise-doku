import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// MOCK - replace in logic phase. The real game screen will own playing, won
// and lost; here the debug buttons set the phase directly.

enum GamePhase { playing, won, lost, paused }

class GameScreenState extends Equatable {
  const GameScreenState({
    this.phase = GamePhase.playing,
    this.level = 7,
    this.moves = 24,
    this.movesPar = 18,
    this.stars = 3,
    this.coinReward = 60,
  });

  final GamePhase phase;
  final int level;
  final int moves;
  final int movesPar;
  final int stars;
  final int coinReward;

  GameScreenState copyWith({
    GamePhase? phase,
    int? level,
    int? moves,
    int? movesPar,
    int? stars,
    int? coinReward,
  }) =>
      GameScreenState(
        phase: phase ?? this.phase,
        level: level ?? this.level,
        moves: moves ?? this.moves,
        movesPar: movesPar ?? this.movesPar,
        stars: stars ?? this.stars,
        coinReward: coinReward ?? this.coinReward,
      );

  @override
  List<Object?> get props => [phase, level, moves, movesPar, stars, coinReward];
}

/// MOCK - replace in logic phase.
class GameScreenMock extends Notifier<GameScreenState> {
  @override
  GameScreenState build() => const GameScreenState();

  void start(int level) {
    state = GameScreenState(level: level);
  }

  void setPhase(GamePhase phase) => state = state.copyWith(phase: phase);

  void forceWin() => state = state.copyWith(
        phase: GamePhase.won,
        stars: 3,
        coinReward: 60,
      );

  void forceLose() => state = state.copyWith(phase: GamePhase.lost);

  void consumeMove() {
    if (state.moves <= 0) return;
    state = state.copyWith(moves: state.moves - 1);
  }

  void reset() => state = const GameScreenState();
}

final NotifierProvider<GameScreenMock, GameScreenState>
    gameScreenMockProvider =
    NotifierProvider<GameScreenMock, GameScreenState>(GameScreenMock.new);
