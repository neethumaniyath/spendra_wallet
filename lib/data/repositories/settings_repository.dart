import '../database/app_database.dart';

abstract class SettingsKeys {
  static const currency = 'currency';
  static const themeMode = 'theme_mode'; // 'system' | 'light' | 'dark'
}

class SettingsRepository {
  final AppDatabase _db;
  SettingsRepository(this._db);

  /// Live map of all settings. Emits on every change.
  Stream<Map<String, String>> watchAll() {
    return _db.select(_db.settings).watch().map(
          (rows) => {for (final row in rows) row.key: row.value},
    );
  }

  Future<void> set(String key, String value) {
    return _db.into(_db.settings).insertOnConflictUpdate(
      SettingsCompanion.insert(key: key, value: value),
    );
  }
}
