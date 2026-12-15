/// A tiny key-value store of JSON documents, one file (or map entry) per name.
abstract class JsonStore {
  /// Reads the document [name], or null when it does not exist or is corrupt.
  Future<Map<String, dynamic>?> read(String name);

  /// Writes the document [name] as a whole.
  Future<void> write(String name, Map<String, dynamic> data);

  /// Removes the document [name] and any backups.
  Future<void> delete(String name);
}
