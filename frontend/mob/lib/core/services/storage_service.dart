/// Contract for key-value local storage services.
///
/// Swap [InMemoryStorageService] for a persistent implementation
/// (e.g. `shared_preferences` or `flutter_secure_storage`) without modifying
/// feature controllers.
abstract interface class StorageService {
  /// Reads a string value for [key], returning `null` if absent.
  Future<String?> readString(String key);

  /// Persists a string [value] under [key].
  Future<void> writeString(String key, String value);

  /// Removes the entry stored at [key].
  Future<void> remove(String key);

  /// Clears all entries managed by this storage instance.
  Future<void> clear();
}

/// Default in-memory [StorageService] implementation for bootstrapping and tests.
class InMemoryStorageService implements StorageService {
  final Map<String, String> _store = <String, String>{};

  @override
  Future<String?> readString(String key) async => _store[key];

  @override
  Future<void> writeString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}
