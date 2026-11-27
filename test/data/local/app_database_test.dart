import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/data/local/app_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('ONB-01 schema v2', () {
    Future<Set<String>> tables(AppDatabase d) async =>
        (await d
                .customSelect(
                  "SELECT name FROM sqlite_master WHERE type = 'table'",
                )
                .get())
            .map((r) => r.read<String>('name'))
            .toSet();

    test('fresh install has the profile and snapshot tables', () async {
      expect(
        await tables(db),
        containsAll(['user_profiles', 'body_snapshots']),
      );
    });

    test('v1 -> v2 upgrade adds them and keeps existing data', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v1 = AppDatabase(NativeDatabase(file));
      await v1.writeMeta('auth.choiceMade', 'true');
      await v1.customStatement('DROP TABLE user_profiles');
      await v1.customStatement('DROP TABLE body_snapshots');
      await v1.customStatement('DROP TABLE workout_templates');
      await v1.customStatement('DROP TABLE cycles');
      await v1.customStatement('DROP TABLE schedule_days');
      await v1.customStatement('PRAGMA user_version = 1');
      await v1.close();

      final v2 = AppDatabase(NativeDatabase(file));
      addTearDown(v2.close);
      expect(
        await tables(v2),
        containsAll(['user_profiles', 'body_snapshots']),
      );
      expect(await v2.readMeta('auth.choiceMade'), 'true');
    });
  });

  group('WKT-01 schema v3', () {
    test('v2 -> v3 upgrade adds workout_templates and keeps data', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v2 = AppDatabase(NativeDatabase(file));
      await v2.writeMeta('onboarding.done', 'true');
      await v2.customStatement('DROP TABLE workout_templates');
      await v2.customStatement('DROP TABLE cycles');
      await v2.customStatement('DROP TABLE schedule_days');
      await v2.customStatement('PRAGMA user_version = 2');
      await v2.close();

      final v3 = AppDatabase(NativeDatabase(file));
      addTearDown(v3.close);
      final names =
          (await v3
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type = 'table'",
                  )
                  .get())
              .map((r) => r.read<String>('name'));
      expect(names, contains('workout_templates'));
      expect(await v3.readMeta('onboarding.done'), 'true');
    });
  });

  group('SCH-01 schema v4', () {
    test('v3 -> v4 upgrade adds cycles and keeps data', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v3 = AppDatabase(NativeDatabase(file));
      await v3.writeMeta('workout.startersSeeded', 'true');
      await v3.customStatement('DROP TABLE cycles');
      await v3.customStatement('DROP TABLE schedule_days');
      await v3.customStatement('PRAGMA user_version = 3');
      await v3.close();

      final v4 = AppDatabase(NativeDatabase(file));
      addTearDown(v4.close);
      final names =
          (await v4
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type = 'table'",
                  )
                  .get())
              .map((r) => r.read<String>('name'));
      expect(names, contains('cycles'));
      expect(await v4.readMeta('workout.startersSeeded'), 'true');
    });
  });

  group('SCH-02 schema v5', () {
    test('v4 -> v5 upgrade adds schedule_days and keeps data', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v4 = AppDatabase(NativeDatabase(file));
      await v4.writeMeta('workout.startersSeeded', 'true');
      await v4.customStatement('DROP TABLE schedule_days');
      await v4.customStatement('ALTER TABLE cycles DROP COLUMN mode');
      await v4.customStatement('PRAGMA user_version = 4');
      await v4.close();

      final v5 = AppDatabase(NativeDatabase(file));
      addTearDown(v5.close);
      final names =
          (await v5
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type = 'table'",
                  )
                  .get())
              .map((r) => r.read<String>('name'));
      expect(names, contains('schedule_days'));
      expect(await v5.readMeta('workout.startersSeeded'), 'true');
    });

    test('AC13 one record per cycle and calendar date', () async {
      ScheduleDaysCompanion row(String id, String cycle) =>
          ScheduleDaysCompanion.insert(
            id: Value(id),
            cycleId: cycle,
            date: DateTime.utc(2026, 11, 22),
            dayId: 'd1',
            dayIndex: 0,
            status: 'done',
            updatedAt: DateTime.utc(2026, 11, 22),
          );
      await db.into(db.scheduleDays).insert(row('a', 'c1'));
      await db.into(db.scheduleDays).insert(row('b', 'c2'));
      await expectLater(
        db.into(db.scheduleDays).insert(row('c', 'c1')),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('SCH-03 schema v6', () {
    test(
      'v5 -> v6 adds cycles.mode; existing cycles read as Rolling',
      () async {
        final dir = await Directory.systemTemp.createTemp('rf_migration');
        addTearDown(() => dir.delete(recursive: true));
        final file = File('${dir.path}/app.db');

        final v5 = AppDatabase(NativeDatabase(file));
        await v5.customStatement('ALTER TABLE cycles DROP COLUMN mode');
        await v5.customStatement(
          'ALTER TABLE schedule_days DROP COLUMN workout_id',
        );
        await v5.customStatement(
          'ALTER TABLE schedule_days DROP COLUMN linked_date',
        );
        await v5.customStatement(
          'INSERT INTO cycles (id, name, days, is_active, start_date, '
          "start_day_index, updated_at, sync_state) VALUES ('c1', 'PPL', '[]', "
          "1, '2026-11-23T00:00:00.000Z', 0, '2026-11-23T00:00:00.000Z', "
          "'pending')",
        );
        await v5.customStatement('PRAGMA user_version = 5');
        await v5.close();

        final v6 = AppDatabase(NativeDatabase(file));
        addTearDown(v6.close);
        final row = await v6.select(v6.cycles).getSingle();
        expect((row.name, row.mode), ('PPL', 'rolling'));
      },
    );
  });

  group('SCH-04 schema v7', () {
    test(
      'v6 -> v7 adds workout_id and linked_date; old rows read null',
      () async {
        final dir = await Directory.systemTemp.createTemp('rf_migration');
        addTearDown(() => dir.delete(recursive: true));
        final file = File('${dir.path}/app.db');

        final v6 = AppDatabase(NativeDatabase(file));
        await v6.customStatement(
          'ALTER TABLE schedule_days DROP COLUMN workout_id',
        );
        await v6.customStatement(
          'ALTER TABLE schedule_days DROP COLUMN linked_date',
        );
        await v6.customStatement(
          'INSERT INTO schedule_days (id, cycle_id, date, day_id, day_index, '
          "status, updated_at, sync_state) VALUES ('r1', 'c1', "
          "'2026-11-23T00:00:00.000Z', 'd1', 0, 'done', "
          "'2026-11-23T00:00:00.000Z', 'pending')",
        );
        await v6.customStatement('PRAGMA user_version = 6');
        await v6.close();

        final v7 = AppDatabase(NativeDatabase(file));
        addTearDown(v7.close);
        final row = await v7.select(v7.scheduleDays).getSingle();
        expect(
          (row.status, row.workoutId, row.linkedDate),
          ('done', null, null),
        );
      },
    );
  });

  group('SCH-05 schema v8', () {
    test('v7 -> v8 adds the schedule_days date index', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v7 = AppDatabase(NativeDatabase(file));
      await v7.customStatement('DROP INDEX schedule_days_date');
      await v7.customStatement('PRAGMA user_version = 7');
      await v7.close();

      final v8 = AppDatabase(NativeDatabase(file));
      addTearDown(v8.close);
      final names = await v8
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND name = 'schedule_days_date'",
          )
          .get();
      expect(names, hasLength(1));
    });
  });

  group('LOG-01 schema v9', () {
    test('v8 -> v9 adds workout sessions and their sets', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v8 = AppDatabase(NativeDatabase(file));
      await v8.customStatement('DROP TABLE workout_sessions');
      await v8.customStatement('DROP TABLE session_sets');
      await v8.customStatement('PRAGMA user_version = 8');
      await v8.close();

      final v9 = AppDatabase(NativeDatabase(file));
      addTearDown(v9.close);
      expect(await v9.select(v9.workoutSessions).get(), isEmpty);
      expect(await v9.select(v9.sessionSets).get(), isEmpty);
    });
  });

  group('LOG-02 schema v10', () {
    test('v9 -> v10 adds session_sets.is_pr, false for old sets', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v9 = AppDatabase(NativeDatabase(file));
      await v9.customStatement('ALTER TABLE session_sets DROP COLUMN is_pr');
      await v9.customStatement('ALTER TABLE workout_sessions DROP COLUMN rest');
      await v9.customStatement(
        'INSERT INTO session_sets (id, session_id, row_id, exercise_id, '
        "set_no, kg, logged_at, updated_at) VALUES ('a', 's', 'r', 'e', 1, "
        "60, '2026-11-23T00:00:00.000Z', '2026-11-23T00:00:00.000Z')",
      );
      await v9.customStatement('PRAGMA user_version = 9');
      await v9.close();

      final v10 = AppDatabase(NativeDatabase(file));
      addTearDown(v10.close);
      expect((await v10.select(v10.sessionSets).getSingle()).isPr, isFalse);
    });
  });

  group('LOG-03 schema v11', () {
    test('v10 -> v11 adds workout_sessions.rest', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v10 = AppDatabase(NativeDatabase(file));
      await v10.customStatement(
        'ALTER TABLE workout_sessions DROP COLUMN rest',
      );
      await v10.customStatement('PRAGMA user_version = 10');
      await v10.close();

      final v11 = AppDatabase(NativeDatabase(file));
      addTearDown(v11.close);
      expect(await v11.select(v11.workoutSessions).get(), isEmpty);
    });
  });

  group('LOG-05 schema v12', () {
    test('v11 -> v12 adds workout_sessions.note and its index', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v11 = AppDatabase(NativeDatabase(file));
      await v11.customStatement('DROP INDEX workout_sessions_template_ended');
      await v11.customStatement(
        'ALTER TABLE workout_sessions DROP COLUMN note',
      );
      await v11.customStatement('PRAGMA user_version = 11');
      await v11.close();

      final v12 = AppDatabase(NativeDatabase(file));
      addTearDown(v12.close);
      expect(await v12.select(v12.workoutSessions).get(), isEmpty);
      final idx = await v12
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND name = 'workout_sessions_template_ended'",
          )
          .get();
      expect(idx, hasLength(1));
    });
  });

  group('EXL-03 schema v13', () {
    test('v12 -> v13 adds custom_exercises', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v12 = AppDatabase(NativeDatabase(file));
      await v12.customStatement('DROP TABLE custom_exercises');
      await v12.customStatement('PRAGMA user_version = 12');
      await v12.close();

      final v13 = AppDatabase(NativeDatabase(file));
      addTearDown(v13.close);
      expect(await v13.select(v13.customExercises).get(), isEmpty);
    });
  });

  group('BOD-01 schema v14', () {
    test('v13 -> v14 adds the body snapshot columns', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v13 = AppDatabase(NativeDatabase(file));
      for (final c in [
        'neck_cm',
        'hip_cm',
        'scale_body_fat_pct',
        'activity',
        'results',
      ]) {
        await v13.customStatement('ALTER TABLE body_snapshots DROP COLUMN $c');
      }
      await v13.customStatement('PRAGMA user_version = 13');
      await v13.close();

      final v14 = AppDatabase(NativeDatabase(file));
      addTearDown(v14.close);
      expect(await v14.select(v14.bodySnapshots).get(), isEmpty);
    });
  });

  group('GOL-01 schema v15', () {
    test('v14 -> v15 adds goals', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v14 = AppDatabase(NativeDatabase(file));
      await v14.customStatement('DROP TABLE goals');
      await v14.customStatement('PRAGMA user_version = 14');
      await v14.close();

      final v15 = AppDatabase(NativeDatabase(file));
      addTearDown(v15.close);
      expect(await v15.select(v15.goals).get(), isEmpty);
    });
  });

  group('SET-01 schema v16', () {
    test('v15 -> v16 adds the settings columns', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v15 = AppDatabase(NativeDatabase(file));
      for (final c in [
        'default_rest_sec',
        'bar_kg_metric',
        'bar_kg_imperial',
        'plates_metric',
        'plates_imperial',
      ]) {
        await v15.customStatement('ALTER TABLE user_profiles DROP COLUMN $c');
      }
      await v15.customStatement('PRAGMA user_version = 15');
      await v15.close();

      final v16 = AppDatabase(NativeDatabase(file));
      addTearDown(v16.close);
      expect(await v16.select(v16.userProfiles).get(), isEmpty);
    });
  });

  group('BOD-02 schema v18', () {
    test('v17 -> v18 adds progress_photos and its index', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v17 = AppDatabase(NativeDatabase(file));
      await v17.customStatement('DROP TABLE progress_photos');
      await v17.customStatement('PRAGMA user_version = 17');
      await v17.close();

      final v18 = AppDatabase(NativeDatabase(file));
      addTearDown(v18.close);
      expect(await v18.select(v18.progressPhotos).get(), isEmpty);
      final indexes =
          (await v18
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type = 'index'",
                  )
                  .get())
              .map((r) => r.read<String>('name'));
      expect(indexes, contains('progress_photos_pose_date'));
    });

    test('v18 -> v19 adds goal_check_ins and its index', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v18 = AppDatabase(NativeDatabase(file));
      await v18.customStatement('DROP TABLE goal_check_ins');
      await v18.customStatement('PRAGMA user_version = 18');
      await v18.close();

      final v19 = AppDatabase(NativeDatabase(file));
      addTearDown(v19.close);
      expect(await v19.select(v19.goalCheckIns).get(), isEmpty);
      final indexes =
          (await v19
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type = 'index'",
                  )
                  .get())
              .map((r) => r.read<String>('name'));
      expect(indexes, contains('goal_check_ins_goal'));
    });

    test('v19 -> v20 gives sets a kind and failure flag', () async {
      final dir = await Directory.systemTemp.createTemp('rf_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final v19 = AppDatabase(NativeDatabase(file));
      await v19
          .into(v19.sessionSets)
          .insert(
            SessionSetsCompanion.insert(
              id: 'x',
              sessionId: 's',
              rowId: 'r',
              exerciseId: 'e',
              setNo: 1,
              kg: 60,
              loggedAt: DateTime.utc(2026, 11, 1),
              updatedAt: DateTime.utc(2026, 11, 1),
            ),
          );
      await v19.customStatement('ALTER TABLE session_sets DROP COLUMN kind');
      await v19.customStatement(
        'ALTER TABLE session_sets DROP COLUMN to_failure',
      );
      await v19.customStatement('PRAGMA user_version = 19');
      await v19.close();

      final v20 = AppDatabase(NativeDatabase(file));
      addTearDown(v20.close);
      final row = (await v20.select(v20.sessionSets).get()).single;
      expect((row.kind, row.toFailure), ('working', false));
    });
  });

  group('FND-03 AppDatabase', () {
    test('schema v1 creates catalog, muscles, FTS, meta and outbox', () async {
      expect(db.schemaVersion, 20);
      final names =
          (await db
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type IN ('table') ORDER BY name",
                  )
                  .get())
              .map((r) => r.read<String>('name'))
              .toSet();
      expect(
        names,
        containsAll([
          'catalog_exercises',
          'exercise_muscles',
          'exercise_fts',
          'app_meta',
          'outbox',
        ]),
      );
      final indexes =
          (await db
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type = 'index'",
                  )
                  .get())
              .map((r) => r.read<String>('name'));
      expect(indexes, contains('exercise_muscles_muscle'));
    });

    test('app meta reads and writes values', () async {
      expect(await db.readMeta('catalogVersion'), isNull);
      await db.writeMeta('catalogVersion', '1');
      await db.writeMeta('catalogVersion', '2');
      expect(await db.readMeta('catalogVersion'), '2');
    });
  });
}
