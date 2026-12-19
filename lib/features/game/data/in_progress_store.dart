import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_store.dart';
import '../../../core/storage/write_queue.dart';
import '../../profile/application/profile_controller.dart';
import '../domain/models/game_state.dart';

/// The saved game in progress: board, moves, hint and clear flags.
class InProgressGame {
  const InProgressGame({
    required this.level,
    required this.game,
    this.freeHintUsed = false,
    this.clearUsedFree = false,
    this.level1TutorialActive = false,
    this.clearDecoysTutorialActive = false,
    this.attemptId = '',
    this.extraMovesUsed = false,
    this.actionsAccepted = 0,
    this.heartCharged = false,
  });

  static const int schemaVersion = 1;

  final int level;
  final GameState game;
  final bool freeHintUsed;
  final bool clearUsedFree;
  final bool level1TutorialActive;
  final bool clearDecoysTutorialActive;

  /// Stable id of this level attempt, for the extra-moves refund grant.
  final String attemptId;

  /// True once the one extra-moves offer of this attempt was used.
  final bool extraMovesUsed;

  /// Accepted player actions in this attempt. 0 means not started.
  final int actionsAccepted;

  /// True once this attempt cost a heart (loss or charged leave).
  final bool heartCharged;

  /// The restored game never carries undo history: Undo starts empty.
  GameState get gameWithoutHistory => game.copyWith(history: const []);

  Map<String, Object?> toJson() {
    final json = game.toJson();
    // Undo history is not restored.
    json['history'] = const [];
    return {
      'schemaVersion': schemaVersion,
      'level': level,
      'game': json,
      'freeHintUsed': freeHintUsed,
      'clearUsedFree': clearUsedFree,
      'level1TutorialActive': level1TutorialActive,
      'clearDecoysTutorialActive': clearDecoysTutorialActive,
      'attemptId': attemptId,
      'extraMovesUsed': extraMovesUsed,
      'actionsAccepted': actionsAccepted,
      'heartCharged': heartCharged,
    };
  }

  /// Throws on an incompatible or corrupt shape.
  factory InProgressGame.fromJson(Map<String, Object?> json) {
    final version = json['schemaVersion'];
    if (version != schemaVersion) {
      throw FormatException('In-progress schema $version is not supported');
    }
    final rawGame = Map<String, Object?>.from(json['game']! as Map);
    final game = GameState.fromJson(rawGame);
    final rawActions = json['actionsAccepted'];
    final int actionsAccepted;
    if (rawActions is int) {
      actionsAccepted = rawActions < 0 ? 0 : rawActions;
    } else {
      // Old save without the field: started when a player die is on the
      // board, moves were used, or old undo history exists. Locked dice are
      // part of the level, not a player action.
      final rawHistory = rawGame['history'];
      final hasHistory = rawHistory is List && rawHistory.isNotEmpty;
      final hasPlayerDie = game.dice.values.any((die) => !die.isLocked);
      actionsAccepted = (hasPlayerDie || game.movesUsed > 0 || hasHistory)
          ? 1
          : 0;
    }
    return InProgressGame(
      level: json['level']! as int,
      game: game,
      freeHintUsed: json['freeHintUsed'] as bool? ?? false,
      clearUsedFree: json['clearUsedFree'] as bool? ?? false,
      level1TutorialActive: json['level1TutorialActive'] as bool? ?? false,
      clearDecoysTutorialActive:
          json['clearDecoysTutorialActive'] as bool? ?? false,
      attemptId: json['attemptId'] as String? ?? '',
      extraMovesUsed: json['extraMovesUsed'] as bool? ?? false,
      actionsAccepted: actionsAccepted,
      heartCharged: json['heartCharged'] as bool? ?? false,
    );
  }
}

/// Saves and restores `game_in_progress.json` through the write queue.
class InProgressStore {
  InProgressStore(this._store, this._queue);

  static const String name = 'game_in_progress';

  final JsonStore _store;
  final WriteQueue _queue;

  /// Loads the saved game, or null. A corrupt or incompatible save is deleted
  /// with a log warning.
  Future<InProgressGame?> load() async {
    final raw = await _store.read(name);
    if (raw == null) return null;
    try {
      return InProgressGame.fromJson(raw);
    } catch (error) {
      developer.log(
        'Deleting corrupt or incompatible game save: $error',
        name: 'InProgressStore',
      );
      await _queue.deleteNow(name);
      return null;
    }
  }

  /// Loads only a save for [level] whose game is still being played. A save
  /// for another level is deleted and ignored.
  Future<InProgressGame?> loadFor(int level) async {
    final saved = await load();
    if (saved == null) return null;
    if (saved.level != level || saved.game.isOver) {
      await delete();
      return null;
    }
    return saved;
  }

  void save(InProgressGame game) {
    _queue.scheduleWrite(name, game.toJson());
  }

  Future<void> delete() => _queue.deleteNow(name);
}

final Provider<InProgressStore> inProgressStoreProvider =
    Provider<InProgressStore>((ref) {
      return InProgressStore(
        ref.watch(storeProvider),
        ref.watch(writeQueueProvider),
      );
    });
