import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/core/metrics/units.dart';
import 'package:repforge/data/local/app_database.dart';
import 'package:repforge/features/export/data/drift_export_reader.dart';
import 'package:repforge/features/export/domain/data_exporter.dart';

DateTime d(int day, [int h = 0]) => DateTime.utc(2026, 11, day, h);

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> session(String id, {DateTime? ended, DateTime? deleted}) async {
    await db
        .into(db.workoutSessions)
        .insert(
          WorkoutSessionsCompanion.insert(
            id: Value(id),
            name: 'Push',
            exercises:
                '[{"id":"r1","exerciseId":"cx","name":"My Press",'
                '"note":"Slow"}]',
            date: d(23),
            startedAt: d(23, 9),
            endedAt: Value(ended),
            deletedAt: Value(deleted),
            updatedAt: d(23, 10),
            rest: const Value('{"left":30}'),
          ),
        );
    await db
        .into(db.sessionSets)
        .insert(
          SessionSetsCompanion.insert(
            id: '$id-s1',
            sessionId: id,
            rowId: 'r1',
            exerciseId: 'cx',
            setNo: 1,
            kg: 50,
            reps: const Value(8),
            loggedAt: d(23, 9),
            updatedAt: d(23, 9),
          ),
        );
  }

  group('SYN-03 export reader', () {
    test('AC8 an empty phone reads as no data, metric', () async {
      final data = await DriftExportReader(db).read();
      expect(data.units, UnitSystem.metric);
      expect(data.profile, isNull);
      expect(data.workouts, isEmpty);
    });

    test(
      'AC7 deleted records and a workout in progress are left out',
      () async {
        await session('done', ended: d(23, 10));
        await session('live');
        await session('gone', ended: d(23, 10), deleted: d(24));
        await db
            .into(db.bodySnapshots)
            .insert(
              BodySnapshotsCompanion.insert(
                id: const Value('b1'),
                date: d(20),
                weightKg: const Value(80),
                updatedAt: d(20),
              ),
            );
        await db
            .into(db.bodySnapshots)
            .insert(
              BodySnapshotsCompanion.insert(
                id: const Value('b2'),
                date: d(21),
                weightKg: const Value(81),
                updatedAt: d(21),
                deletedAt: Value(d(22)),
              ),
            );
        final data = await DriftExportReader(db).read();
        expect(data.workouts.map((w) => w['id']), ['done']);
        expect(data.bodySnapshots.map((b) => b['id']), ['b1']);
        final w = data.workouts.single;
        expect(w['sets'], hasLength(1));
        expect(w.containsKey('rest'), isFalse);
        expect(w.containsKey('syncState'), isFalse);
        expect(w['endedAt'], d(23, 10));
        // JSON text comes back as nested values.
        expect((w['exercises']! as List).single, containsPair('note', 'Slow'));
      },
    );

    test('AC7 check-ins and day records of a deleted goal or cycle go '
        'with it', () async {
      for (final (id, deleted) in [('live', null), ('gone', d(5))]) {
        await db
            .into(db.goals)
            .insert(
              GoalsCompanion.insert(
                id: Value(id),
                type: 'bodyWeight',
                startValue: 80,
                targetValue: 75,
                createdAt: d(1),
                updatedAt: d(1),
                deletedAt: Value(deleted),
              ),
            );
        await db
            .into(db.goalCheckIns)
            .insert(
              GoalCheckInsCompanion.insert(
                id: Value('c-$id'),
                goalId: id,
                week: d(2),
                createdAt: d(9),
                updatedAt: d(9),
              ),
            );
        await db
            .into(db.cycles)
            .insert(
              CyclesCompanion.insert(
                id: Value(id),
                name: id,
                days: '[]',
                isActive: deleted == null,
                startDate: d(1),
                startDayIndex: 0,
                updatedAt: d(1),
                deletedAt: Value(deleted),
              ),
            );
        await db
            .into(db.scheduleDays)
            .insert(
              ScheduleDaysCompanion.insert(
                id: Value('s-$id'),
                cycleId: id,
                date: d(3),
                dayId: 'x',
                dayIndex: 0,
                status: 'done',
                updatedAt: d(3),
              ),
            );
      }
      final data = await DriftExportReader(db).read();
      expect(data.goalCheckIns.map((c) => c['id']), ['c-live']);
      expect(data.cycleDays.map((s) => s['id']), ['s-live']);
    });

    test(
      'edge a deleted custom exercise still names its sets and goals',
      () async {
        await db
            .into(db.customExercises)
            .insert(
              CustomExercisesCompanion.insert(
                id: const Value('cx'),
                name: 'My Press',
                equipment: 'barbell',
                primaryMuscles: '["chest"]',
                secondaryMuscles: '[]',
                updatedAt: d(1),
                deletedAt: Value(d(2)),
              ),
            );
        final data = await DriftExportReader(db).read();
        expect(data.customExercises, isEmpty);
        expect(data.exerciseNames['cx'], 'My Press');
      },
    );

    test('AC4 units come from the profile', () async {
      await db
          .into(db.userProfiles)
          .insert(
            UserProfilesCompanion.insert(
              id: const Value('me'),
              units: 'imperial',
              heightCm: const Value(180),
              platesImperial: const Value('[20.41]'),
              updatedAt: d(1),
            ),
          );
      final data = await DriftExportReader(db).read();
      expect(data.units, UnitSystem.imperial);
      expect(data.profile!['heightCm'], 180.0);
      expect(data.profile!['platesImperial'], [20.41]);
    });

    test('AC10 progress per table; cancel stops between tables', () async {
      final seen = <int>[];
      await DriftExportReader(db).read(onStep: seen.add);
      expect(seen.last, DriftExportReader.steps);

      final cancel = ExportCancel();
      await expectLater(
        DriftExportReader(db).read(
          onStep: (n) {
            if (n == 2) cancel.cancel();
          },
          cancel: cancel,
        ),
        throwsA(isA<ExportCancelled>()),
      );
    });
  });
}
