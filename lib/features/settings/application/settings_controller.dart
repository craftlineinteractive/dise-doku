import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/locale_repository.dart';
import '../data/persistent_settings_repository.dart';
import '../data/settings_repository.dart';
import '../domain/settings_state.dart';

/// Loaded before `runApp` by bootstrap. Tests override it directly.
final Provider<SettingsState> initialSettingsProvider = Provider<SettingsState>(
  (ref) => const SettingsState(),
);

/// Defaults for tests; bootstrap overrides it with the persistent one.
final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>(
      (ref) => InMemorySettingsRepository(ref.watch(initialSettingsProvider)),
    );

/// Defaults for tests; bootstrap overrides it with the persistent one.
final Provider<LocaleRepository> localeRepositoryProvider =
    Provider<LocaleRepository>((ref) => InMemoryLocaleRepository());

/// The live settings. Every toggle saves through the repository.
class SettingsController extends Notifier<SettingsState> {
  @override
  SettingsState build() => ref.watch(initialSettingsProvider);

  void _set(SettingsState next) {
    state = next;
    ref.read(settingsRepositoryProvider).save(next);
  }

  void setMusic(bool value) => _set(state.copyWith(music: value));

  void setSfx(bool value) => _set(state.copyWith(sfx: value));

  void setHaptics(bool value) => _set(state.copyWith(haptics: value));

  void setReduceMotion(bool value) =>
      _set(state.copyWith(reduceMotion: value));
}

final NotifierProvider<SettingsController, SettingsState> settingsProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);

// Re-exported so the bootstrap and tests share one type name.
typedef PersistentSettings = PersistentSettingsRepository;
