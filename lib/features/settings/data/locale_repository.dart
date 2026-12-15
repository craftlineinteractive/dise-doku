/// Persistence contract for the picked language tag (null = device language).
abstract interface class LocaleRepository {
  Future<String?> load();

  Future<void> save(String? localeTag);
}

/// In-memory implementation for tests.
class InMemoryLocaleRepository implements LocaleRepository {
  InMemoryLocaleRepository([this._tag]);

  String? _tag;

  @override
  Future<String?> load() async => _tag;

  @override
  Future<void> save(String? localeTag) async {
    _tag = localeTag;
  }
}
