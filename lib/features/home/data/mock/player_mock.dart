import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// MOCK - replace in logic phase. This file holds the player profile that the
// real save/profile layer will own later.

/// The four in-game boosters.
enum BoosterKind { hint, undo, clearDecoys, reveal }

extension BoosterKindLabel on BoosterKind {
  String get label => switch (this) {
        BoosterKind.hint => 'Hint',
        BoosterKind.undo => 'Undo',
        BoosterKind.clearDecoys => 'Clear',
        BoosterKind.reveal => 'Reveal',
      };
}

class PlayerState extends Equatable {
  const PlayerState({
    required this.coins,
    required this.hearts,
    required this.maxHearts,
    required this.nextHeartText,
    required this.currentLevel,
    required this.highestUnlocked,
    required this.starsByLevel,
    required this.boosters,
    required this.tutorialSeen,
    this.clearDecoysTutorialSeen = false,
    this.openedChests = const {},
    this.chests = 0,
  });

  /// MOCK starting state: level 7, 3 of 5 hearts, 240 coins.
  factory PlayerState.mock() => const PlayerState(
        coins: 240,
        hearts: 3,
        maxHearts: 5,
        nextHeartText: '12:34',
        currentLevel: 7,
        highestUnlocked: 7,
        starsByLevel: {1: 3, 2: 2, 3: 3, 4: 1, 5: 3, 6: 2},
        boosters: {
          BoosterKind.hint: 1,
          BoosterKind.undo: 2,
          BoosterKind.clearDecoys: 1,
          BoosterKind.reveal: 1,
        },
        tutorialSeen: false,
        clearDecoysTutorialSeen: false,
      );

  final int coins;
  final int hearts;
  final int maxHearts;
  final String nextHeartText;
  final int currentLevel;
  final int highestUnlocked;
  final Map<int, int> starsByLevel;
  final Map<BoosterKind, int> boosters;
  final bool tutorialSeen;

  /// True once the forced Clear Decoys tutorial of level 12 was completed.
  final bool clearDecoysTutorialSeen;

  /// Chest numbers the player already opened (1 is the level 20 chest).
  final Set<int> openedChests;

  /// Chest items from the daily reward, for the save layer later.
  final int chests;

  bool get isOutOfHearts => hearts <= 0;

  int starsFor(int level) => starsByLevel[level] ?? 0;

  int boosterCount(BoosterKind kind) => boosters[kind] ?? 0;

  PlayerState copyWith({
    int? coins,
    int? hearts,
    int? maxHearts,
    String? nextHeartText,
    int? currentLevel,
    int? highestUnlocked,
    Map<int, int>? starsByLevel,
    Map<BoosterKind, int>? boosters,
    bool? tutorialSeen,
    bool? clearDecoysTutorialSeen,
    Set<int>? openedChests,
    int? chests,
  }) =>
      PlayerState(
        coins: coins ?? this.coins,
        hearts: hearts ?? this.hearts,
        maxHearts: maxHearts ?? this.maxHearts,
        nextHeartText: nextHeartText ?? this.nextHeartText,
        currentLevel: currentLevel ?? this.currentLevel,
        highestUnlocked: highestUnlocked ?? this.highestUnlocked,
        starsByLevel: starsByLevel ?? this.starsByLevel,
        boosters: boosters ?? this.boosters,
        tutorialSeen: tutorialSeen ?? this.tutorialSeen,
        clearDecoysTutorialSeen:
            clearDecoysTutorialSeen ?? this.clearDecoysTutorialSeen,
        openedChests: openedChests ?? this.openedChests,
        chests: chests ?? this.chests,
      );

  @override
  List<Object?> get props => [
        coins,
        hearts,
        maxHearts,
        nextHeartText,
        currentLevel,
        highestUnlocked,
        starsByLevel,
        boosters,
        tutorialSeen,
        clearDecoysTutorialSeen,
        openedChests,
        chests,
      ];
}

/// MOCK - replace in logic phase.
class PlayerMock extends Notifier<PlayerState> {
  @override
  PlayerState build() => PlayerState.mock();

  void addCoins(int amount) {
    state = state.copyWith(coins: state.coins + amount);
  }

  /// Returns false when the player cannot pay.
  bool spendCoins(int amount) {
    if (state.coins < amount) return false;
    state = state.copyWith(coins: state.coins - amount);
    return true;
  }

  void addHearts(int amount) {
    state = state.copyWith(
      hearts: (state.hearts + amount).clamp(0, state.maxHearts),
    );
  }

  void loseHeart() {
    if (state.hearts <= 0) return;
    state = state.copyWith(hearts: state.hearts - 1);
  }

  void useBooster(BoosterKind kind) {
    final count = state.boosterCount(kind);
    if (count <= 0) return;
    state = state.copyWith(
      boosters: {...state.boosters, kind: count - 1},
    );
  }

  void addChests(int amount) =>
      state = state.copyWith(chests: state.chests + amount);

  void addBoosters(BoosterKind kind, int amount) {
    state = state.copyWith(
      boosters: {...state.boosters, kind: state.boosterCount(kind) + amount},
    );
  }

  void markTutorialSeen() => state = state.copyWith(tutorialSeen: true);

  void markClearDecoysTutorialSeen() =>
      state = state.copyWith(clearDecoysTutorialSeen: true);

  /// Continue on the completed screen moves the player forward.
  void setCurrentLevel(int level) => state = state.copyWith(currentLevel: level);

  bool hasOpenedChest(int number) => state.openedChests.contains(number);

  void markChestOpened(int number) => state = state.copyWith(
    openedChests: {...state.openedChests, number},
  );

  void unlockNextLevel(int level) {
    if (level <= state.highestUnlocked) return;
    state = state.copyWith(highestUnlocked: level);
  }

  void recordStars(int level, int stars) {
    final best = state.starsFor(level);
    if (stars <= best) return;
    state = state.copyWith(
      starsByLevel: {...state.starsByLevel, level: stars},
    );
  }

  void reset() => state = PlayerState.mock();
}

final NotifierProvider<PlayerMock, PlayerState> playerMockProvider =
    NotifierProvider<PlayerMock, PlayerState>(PlayerMock.new);

/// Progression is linear: the player always plays their current level.
/// MOCK - the real save layer will own this value.
final Provider<int> currentLevelProvider = Provider<int>(
  (ref) => ref.watch(playerMockProvider.select((player) => player.currentLevel)),
);
