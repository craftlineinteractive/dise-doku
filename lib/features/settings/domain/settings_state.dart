import 'package:equatable/equatable.dart';

/// The four saved settings toggles.
class SettingsState extends Equatable {
  const SettingsState({
    this.music = true,
    this.sfx = true,
    this.haptics = true,
    this.reduceMotion = false,
  });

  final bool music;
  final bool sfx;
  final bool haptics;

  /// Skips entrance animations on every page.
  final bool reduceMotion;

  SettingsState copyWith({
    bool? music,
    bool? sfx,
    bool? haptics,
    bool? reduceMotion,
  }) =>
      SettingsState(
        music: music ?? this.music,
        sfx: sfx ?? this.sfx,
        haptics: haptics ?? this.haptics,
        reduceMotion: reduceMotion ?? this.reduceMotion,
      );

  Map<String, Object?> toJson() => {
    'musicOn': music,
    'sfxOn': sfx,
    'hapticsOn': haptics,
    'reduceMotion': reduceMotion,
  };

  factory SettingsState.fromJson(Map<String, Object?> json) => SettingsState(
    music: json['musicOn'] is bool ? json['musicOn']! as bool : true,
    sfx: json['sfxOn'] is bool ? json['sfxOn']! as bool : true,
    haptics: json['hapticsOn'] is bool ? json['hapticsOn']! as bool : true,
    reduceMotion: json['reduceMotion'] is bool
        ? json['reduceMotion']! as bool
        : false,
  );

  @override
  List<Object?> get props => [music, sfx, haptics, reduceMotion];
}
