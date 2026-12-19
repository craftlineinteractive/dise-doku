import 'package:equatable/equatable.dart';

/// One attempt at a level. Stored inside `game_in_progress.json` (not in the
/// profile), so the profile schema does not change.
///
/// [actionsAccepted] counts engine-accepted player actions (place, move,
/// replace, remove, undo, hint, clear decoys, reveal). A rejected action does
/// not count. [heartCharged] is true once this attempt cost a heart (loss or
/// charged leave); the "+3 moves" refund sets it back to false.
class LevelAttempt extends Equatable {
  const LevelAttempt({
    required this.level,
    required this.attemptId,
    this.actionsAccepted = 0,
    this.heartCharged = false,
  });

  final int level;
  final String attemptId;
  final int actionsAccepted;
  final bool heartCharged;

  bool get hasStarted => actionsAccepted > 0;

  LevelAttempt copyWith({
    String? attemptId,
    int? actionsAccepted,
    bool? heartCharged,
  }) => LevelAttempt(
    level: level,
    attemptId: attemptId ?? this.attemptId,
    actionsAccepted: actionsAccepted ?? this.actionsAccepted,
    heartCharged: heartCharged ?? this.heartCharged,
  );

  LevelAttempt acceptAction() => copyWith(actionsAccepted: actionsAccepted + 1);

  Map<String, Object?> toJson() => {
    'level': level,
    'attemptId': attemptId,
    'actionsAccepted': actionsAccepted,
    'heartCharged': heartCharged,
  };

  factory LevelAttempt.fromJson(Map<String, Object?> json) => LevelAttempt(
    level: json['level'] is int ? json['level']! as int : 1,
    attemptId: json['attemptId'] is String ? json['attemptId']! as String : '',
    actionsAccepted: json['actionsAccepted'] is int
        ? (json['actionsAccepted']! as int).clamp(0, 1 << 30)
        : 0,
    heartCharged: json['heartCharged'] as bool? ?? false,
  );

  @override
  List<Object?> get props => [level, attemptId, actionsAccepted, heartCharged];
}
