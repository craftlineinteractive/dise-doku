import '../domain/settings_state.dart';

/// Persistence contract for the four settings toggles.
abstract interface class SettingsRepository {
  Future<SettingsState> load();

  Future<void> save(SettingsState settings);
}

/// In-memory implementation for tests.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this._value = const SettingsState()]);

  SettingsState _value;

  @override
  Future<SettingsState> load() async => _value;

  @override
  Future<void> save(SettingsState settings) async {
    _value = settings;
  }
}
