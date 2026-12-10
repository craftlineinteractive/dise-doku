import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// MOCK - replace in logic phase. No storage yet: toggles only change memory.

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

  @override
  List<Object?> get props => [music, sfx, haptics, reduceMotion];
}

/// MOCK - replace in logic phase.
class SettingsMock extends Notifier<SettingsState> {
  @override
  SettingsState build() => const SettingsState();

  void setMusic(bool value) => state = state.copyWith(music: value);

  void setSfx(bool value) => state = state.copyWith(sfx: value);

  void setHaptics(bool value) => state = state.copyWith(haptics: value);

  void setReduceMotion(bool value) =>
      state = state.copyWith(reduceMotion: value);
}

final NotifierProvider<SettingsMock, SettingsState> settingsMockProvider =
    NotifierProvider<SettingsMock, SettingsState>(SettingsMock.new);
