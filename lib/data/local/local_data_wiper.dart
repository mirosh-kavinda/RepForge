import 'app_database.dart';

// Removes everything the user owns from this phone. Tables are wiped unless
// listed here, so a new user table is covered without touching this file.
class LocalDataWiper {
  LocalDataWiper(this._db, {this.fileWipes = const []});

  final AppDatabase _db;
  // Files the user owns (BOD-02 photos), removed after the rows.
  final List<Future<void> Function()> fileWipes;

  static const keptTables = {
    'catalog_exercises',
    'exercise_muscles',
    'app_meta',
  };
  static const keptMetaKeys = {catalogVersionKey};

  Future<void> wipeUserData() async {
    await _wipeRows();
    await wipeFiles();
  }

  Future<void> wipeFiles() async {
    for (final wipe in fileWipes) {
      // The rows are gone; a file that won't delete must not stop sign-out.
      try {
        await wipe();
      } on Object {
        continue;
      }
    }
  }

  Future<void> _wipeRows() => _db.transaction(() async {
    for (final table in _db.allTables) {
      if (!keptTables.contains(table.actualTableName)) {
        await _db.delete(table).go();
      }
    }
    await (_db.delete(
      _db.appMeta,
    )..where((m) => m.key.isNotIn(keptMetaKeys))).go();
  });
}
