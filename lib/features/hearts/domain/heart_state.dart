import 'package:equatable/equatable.dart';

import '../../../core/config/game_economy_config.dart';

/// The saved hearts state.
class HeartState extends Equatable {
  const HeartState({
    required this.count,
    this.nextRefillAtUtc,
    this.lastSeenUtc,
    this.unlimitedUntilUtc,
  });

  /// Full hearts, no timer.
  const HeartState.full()
      : count = GameEconomyConfig.maxHearts,
        nextRefillAtUtc = null,
        lastSeenUtc = null,
        unlimitedUntilUtc = null;

  final int count;

  /// UTC millis of the next heart, or null when full.
  final int? nextRefillAtUtc;

  /// UTC millis last seen by a sync. Used for the clock rollback guard.
  final int? lastSeenUtc;

  /// UTC millis until which hearts are unlimited, or null.
  final int? unlimitedUntilUtc;

  bool isUnlimitedAt(DateTime nowUtc) =>
      unlimitedUntilUtc != null &&
      nowUtc.millisecondsSinceEpoch < unlimitedUntilUtc!;

  bool get isFull => count >= GameEconomyConfig.maxHearts;

  static const Object _unset = Object();

  HeartState copyWith({
    int? count,
    Object? nextRefillAtUtc = _unset,
    Object? lastSeenUtc = _unset,
    Object? unlimitedUntilUtc = _unset,
  }) => HeartState(
    count: count ?? this.count,
    nextRefillAtUtc: nextRefillAtUtc == _unset
        ? this.nextRefillAtUtc
        : nextRefillAtUtc as int?,
    lastSeenUtc: lastSeenUtc == _unset
        ? this.lastSeenUtc
        : lastSeenUtc as int?,
    unlimitedUntilUtc: unlimitedUntilUtc == _unset
        ? this.unlimitedUntilUtc
        : unlimitedUntilUtc as int?,
  );

  Map<String, Object?> toJson() => {
    'count': count,
    'nextRefillAtUtc': nextRefillAtUtc,
    'lastSeenUtc': lastSeenUtc,
    'unlimitedUntilUtc': unlimitedUntilUtc,
  };

  static int? _millis(Object? value) =>
      value is int && value > 0 ? value : (value is int ? value : null);

  factory HeartState.fromJson(Map<String, Object?> json) {
    final rawCount = json['count'];
    final count = rawCount is int
        ? rawCount.clamp(0, GameEconomyConfig.maxHearts)
        : GameEconomyConfig.maxHearts;
    return HeartState(
      count: count,
      nextRefillAtUtc: _millis(json['nextRefillAtUtc']),
      lastSeenUtc: _millis(json['lastSeenUtc']),
      unlimitedUntilUtc: _millis(json['unlimitedUntilUtc']),
    );
  }

  @override
  List<Object?> get props => [count, nextRefillAtUtc, lastSeenUtc, unlimitedUntilUtc];
}
