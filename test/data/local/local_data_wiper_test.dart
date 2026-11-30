import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/data/local/app_database.dart';
import 'package:repforge/data/local/local_data_wiper.dart';
import 'package:repforge/data/local/photo_folder.dart';
import 'package:repforge/features/auth/data/auth_local_store.dart';
import 'package:repforge/features/auth/data/providers.dart';
import 'package:repforge/features/library/data/catalog_importer.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final seed = File('assets/exercises/seed.json').readAsStringSync();
    await CatalogImporter(db, loadSeed: () async => seed).run();
  });
  tearDown(() => db.close());

  Future<int> count(String table) async =>
      (await db.customSelect('SELECT count(*) AS c FROM $table').getSingle())
          .read<int>('c');

  group('BOD-02 photo files', () {
    test('AC11 rows go first, then the photo files', () async {
      final order = <String>[];
      await db
          .into(db.progressPhotos)
          .insert(
            ProgressPhotosCompanion.insert(
              updatedAt: DateTime.utc(2026),
              takenAt: DateTime.utc(2026),
              date: DateTime.utc(2026),
              pose: 'front',
              fileName: 'a.jpg',
              thumbName: 'a_t.jpg',
            ),
          );
      await LocalDataWiper(
        db,
        fileWipes: [
          () async =>
              order.add('files after ${await count('progress_photos')} rows'),
        ],
      ).wipeUserData();
      expect(order, ['files after 0 rows']);
    });
  });

  group('AUTH-01 local data wipe', () {
    test(
      'AC8 AC10 wipes user data and auth keys but keeps the catalog',
      () async {
        await db.customInsert(
          'INSERT INTO outbox (entity, entity_id, op, created_at) '
          "VALUES ('note', 'n1', 'create', 0)",
        );
        await db.writeMeta('auth.choiceMade', 'true');

        await LocalDataWiper(db).wipeUserData();

        expect(await count('outbox'), 0);
        expect(await db.readMeta('auth.choiceMade'), isNull);
        expect(await count('catalog_exercises'), 876);
        expect(await count('exercise_fts'), 876);
        expect(await count('exercise_muscles'), greaterThan(0));
        expect(await db.readMeta(catalogVersionKey), isNotNull);
      },
    );

    test('AC10 every table not on the keep list is wiped by default', () {
      const kept = LocalDataWiper.keptTables;
      expect(kept, {'catalog_exercises', 'exercise_muscles', 'app_meta'});
      final wiped = db.allTables
          .map((t) => t.actualTableName)
          .where((n) => !kept.contains(n));
      expect(wiped, contains('outbox'));
    });
  });

  group('DEL-01 files', () {
    test('AC6 an export left in the temp folder goes too', () async {
      final tmp = Directory.systemTemp.createTempSync('del01');
      addTearDown(() => tmp.deleteSync(recursive: true));
      File('${tmp.path}/exports/a.zip').createSync(recursive: true);
      await deleteExports(temp: () async => tmp);
      expect(Directory('${tmp.path}/exports').existsSync(), isFalse);
    });

    test(
      'AC6 edge a file wipe cut short is finished at the next start',
      () async {
        var wipes = 0;
        final wiper = LocalDataWiper(db, fileWipes: [() async => wipes++]);
        final store = AuthLocalStore(db);
        await store.setChoiceMade();
        await finishFileWipe(store, wiper);
        expect(wipes, 0, reason: 'never while someone is signed in');
        await store.clearChoice();
        await finishFileWipe(store, wiper);
        expect(wipes, 1);
      },
    );
  });
}
