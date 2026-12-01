import '../crash/crash_reports.dart' show crashReportsKey;
import '../sync/deletion_marker.dart';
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
  // Crash reports: the phone's choice, not the account's (NFR-09 AC6).
  static const keptMetaKeys = {catalogVersionKey, crashReportsKey};

  // [keepDeletionOf]: an unfinished deletion of this account stays unfinished
  // (DEL-01), in the same transaction so it can't be lost.
  Future<void> wipeUserData({String? keepDeletionOf}) async {
    await _wipeRows(keepDeletionOf);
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

  Future<void> _wipeRows(String? keepOf) => _db.transaction(() async {
    final pending = await DeletionMarker(_db).read();
    for (final table in _db.allTables) {
      if (!keptTables.contains(table.actualTableName)) {
        await _db.delete(table).go();
      }
    }
    await (_db.delete(
      _db.appMeta,
    )..where((m) => m.key.isNotIn(keptMetaKeys))).go();
    if (pending != null && pending.uid == keepOf) {
      await DeletionMarker(_db).write(pending.stage, pending.uid);
    }
  });
}
