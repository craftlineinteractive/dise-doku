import '../../../core/storage/json_store.dart';
import '../../../core/storage/write_queue.dart';
import '../domain/settings_state.dart';
import 'locale_repository.dart';
import 'settings_repository.dart';

/// The in-memory copy of `settings.json`, shared by the settings and locale
/// repositories so one never overwrites the fields of the other.
class SettingsDocument {
  SettingsDocument(this._store, Map<String, dynamic> data)
      : _data = Map<String, dynamic>.of(data);

  static const String name = 'settings';

  final JsonStore _store;
  final Map<String, dynamic> _data;

  JsonStore get store => _store;

  static Future<SettingsDocument> load(JsonStore store) async {
    final raw = await store.read(name);
    return SettingsDocument(store, raw ?? const {});
  }

  Map<String, dynamic> get data => Map<String, dynamic>.of(_data);

  String? get localeTag {
    final value = _data['localeTag'];
    return value is String && value.isNotEmpty ? value : null;
  }

  SettingsState get settings => SettingsState.fromJson(_data);

  /// Merges [patch] into the document and writes the whole file now.
  Future<void> patch(Map<String, Object?> patch, WriteQueue queue) {
    _data.addAll(patch);
    return queue.writeNow(name, data);
  }
}

/// Reads and saves the four toggles in `settings.json`.
class PersistentSettingsRepository implements SettingsRepository {
  PersistentSettingsRepository(this._document, this._queue);

  final SettingsDocument _document;
  final WriteQueue _queue;

  @override
  Future<SettingsState> load() async => _document.settings;

  @override
  Future<void> save(SettingsState settings) =>
      _document.patch(settings.toJson(), _queue);
}

/// Reads and saves the language tag in `settings.json`.
class PersistentLocaleRepository implements LocaleRepository {
  PersistentLocaleRepository(this._document, this._queue);

  final SettingsDocument _document;
  final WriteQueue _queue;

  @override
  Future<String?> load() async => _document.localeTag;

  @override
  Future<void> save(String? localeTag) =>
      _document.patch({'localeTag': localeTag}, _queue);
}
