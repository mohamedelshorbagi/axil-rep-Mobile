import '../sync/sync_database.dart';

/// Small key/value settings that survive sign-out (no personal data).
abstract interface class SettingsStore {
  Future<String?> read(String key);

  /// Stores [value]; null removes the key.
  Future<void> write(String key, String? value);
}

/// [SettingsStore] in the device database ([AppSettings] table).
class DriftSettingsStore implements SettingsStore {
  DriftSettingsStore(this._db);

  final SyncDatabase _db;

  @override
  Future<String?> read(String key) async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.appSettings)..where((s) => s.key.equals(key))).go();
    } else {
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(key: key, value: value),
          );
    }
  }
}

/// [SettingsStore] kept in memory; for tests and as a safe default.
class InMemorySettingsStore implements SettingsStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}
