import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/data/local/app_database.dart';
import 'package:repforge/data/local/local_data_wiper.dart';
import 'package:repforge/data/sync/sync_state.dart';
import 'package:repforge/features/logger/data/drift_session_repository.dart';
import 'package:repforge/features/logger/domain/rest_timer.dart';
import 'package:repforge/features/logger/domain/session_repository.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/schedule/data/drift_day_record_repository.dart';
import 'package:repforge/features/schedule/domain/day_record.dart';

final mon = DateTime.utc(2026, 11, 23);

WorkoutSession draft(String id, {DateTime? date}) => WorkoutSession(
  id: id,
  name: 'Push',
  templateId: 'push',
  exercises: const [
    SessionExercise(id: 'r1', exerciseId: 'bench', name: 'Bench Press'),
    SessionExercise(id: 'r2', exerciseId: 'dips', name: 'Dips'),
  ],
  date: date ?? mon,
  startedAt: DateTime.utc(2026, 11, 23, 9),
  cycleId: 'c1',
  dayId: 'd1',
  dayIndex: 0,
);

LoggedSet set(String id, int n, double kg, {String row = 'r1', int reps = 8}) =>
    LoggedSet(
      id: id,
      rowId: row,
      exerciseId: row == 'r1' ? 'bench' : 'dips',
      setNo: n,
      kg: kg,
      reps: reps,
    );

void main() {
  late AppDatabase db;
  late DriftSessionRepository repo;
  late DriftDayRecordRepository days;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    days = DriftDayRecordRepository(db);
    repo = DriftSessionRepository(
      db,
      days,
      now: () => DateTime.utc(2026, 11, 23, 10),
    );
  });
  tearDown(() => db.close());

  Future<List<(String, OutboxOp)>> outbox() async => [
    for (final r in await db.select(db.outbox).get()) (r.entity, r.op),
  ];

  group('LOG-01 session repository', () {
    test(
      'AC1 AC8 start keeps a copy; the in-progress one is watched',
      () async {
        expect(await repo.watchActive().first, isNull);
        final id = await repo.start(draft('s1'));
        final active = await repo.watchActive().first;
        expect((id, active?.name, active?.exercises.length), ('s1', 'Push', 2));
        expect(await outbox(), isEmpty, reason: 'nothing synced while running');
      },
    );

    test('edge starting again resumes the one in progress', () async {
      await repo.start(draft('s1'));
      expect(await repo.start(draft('s2')), 's1');
      expect(await db.select(db.workoutSessions).get(), hasLength(1));
    });

    test('AC3 AC5 log, change and delete sets; never queued', () async {
      await repo.start(draft('s1'));
      await repo.logSet('s1', set('a', 1, 60));
      await repo.logSet('s1', set('b', 2, 62.5));
      await repo.updateSet('b', kg: 65, reps: 6);
      await repo.deleteSet('a');
      final s = (await repo.watchActive().first)!;
      expect(s.sets.map((x) => (x.id, x.kg, x.reps)), [('b', 65.0, 6)]);
      expect(await outbox(), isEmpty);
    });

    test('AC6 AC7 the workout copy can change', () async {
      await repo.start(draft('s1'));
      await repo.setExercises('s1', const [
        SessionExercise(id: 'r1', exerciseId: 'bench', name: 'Bench Press'),
      ]);
      expect((await repo.watchActive().first)!.exercises, hasLength(1));
    });

    test('NFR-01 a set write takes under 50 ms', () async {
      await repo.start(draft('s1'));
      await repo.logSet('s1', set('warm', 1, 20));
      final sw = Stopwatch()..start();
      await repo.logSet('s1', set('a', 2, 60));
      sw.stop();
      expect(sw.elapsedMilliseconds, lessThan(50));
    });

    test('AC9 NFR-10 finish: one session row queued (plus the SCH-02 day '
        'record), today done, nothing active', () async {
      await repo.start(draft('s1'));
      await repo.logSet('s1', set('a', 1, 60));
      await repo.logSet('s1', set('b', 2, 60));
      await repo.finish('s1');
      expect(await outbox(), [
        ('session', OutboxOp.create),
        ('scheduleDay', OutboxOp.create),
      ]);
      expect(await repo.watchActive().first, isNull);
      final row = await db.select(db.workoutSessions).getSingle();
      expect(row.endedAt, DateTime.utc(2026, 11, 23, 10));
      final day = (await days.watchSince('c1', mon).first).single;
      expect((day.date, day.dayId, day.status), (mon, 'd1', DayStatus.done));
    });

    test('AC9 finish with no sets writes nothing', () async {
      await repo.start(draft('s1'));
      await expectLater(repo.finish('s1'), throwsA(isA<NoSetsLogged>()));
      expect(await outbox(), isEmpty);
      expect(await repo.watchActive().first, isNotNull);
    });

    test('edge finish marks the date it was started for', () async {
      final sun = DateTime.utc(2026, 11, 22);
      await repo.start(draft('s1', date: sun));
      await repo.logSet('s1', set('a', 1, 60));
      await repo.finish('s1');
      expect((await days.watchSince('c1', sun).first).single.date, sun);
    });

    test(
      'edge a date settled missed past midnight is still marked done',
      () async {
        final sun = DateTime.utc(2026, 11, 22);
        await repo.start(draft('s1', date: sun));
        await repo.logSet('s1', set('a', 1, 60));
        await days.writeSettled([
          DayRecord(
            id: 'm',
            cycleId: 'c1',
            date: sun,
            dayId: 'd1',
            dayIndex: 0,
            status: DayStatus.missed,
          ),
        ]);
        await repo.finish('s1');
        expect(
          (await days.watchSince('c1', sun).first).single.status,
          DayStatus.done,
        );
      },
    );

    test(
      'PRG-02 edge a rest day trained past midnight is still marked done',
      () async {
        final sun = DateTime.utc(2026, 11, 22);
        await repo.start(draft('s1', date: sun));
        await repo.logSet('s1', set('a', 1, 60));
        await days.writeSettled([
          DayRecord(
            id: 'r',
            cycleId: 'c1',
            date: sun,
            dayId: 'd1',
            dayIndex: 0,
            status: DayStatus.rest,
          ),
        ]);
        await repo.finish('s1');
        expect(
          (await days.watchSince('c1', sun).first).single.status,
          DayStatus.done,
        );
      },
    );

    test('edge finish keeps a swapped workout on the day', () async {
      await days.plan(
        cycleId: 'c1',
        date: mon,
        dayId: 'd1',
        dayIndex: 0,
        workoutId: 'pull',
      );
      await repo.start(draft('s1'));
      await repo.logSet('s1', set('a', 1, 60));
      await repo.finish('s1');
      final day = (await days.watchSince('c1', mon).first).single;
      expect((day.status, day.workoutId), (DayStatus.done, 'pull'));
    });

    test('AC8 discard removes the workout and its sets', () async {
      await repo.start(draft('s1'));
      await repo.logSet('s1', set('a', 1, 60));
      await repo.discard('s1');
      expect(await repo.watchActive().first, isNull);
      expect(await db.select(db.sessionSets).get(), isEmpty);
      expect(await outbox(), isEmpty);
    });

    test(
      'AC2 last time: the latest finished session with the exercise',
      () async {
        await repo.start(draft('old'));
        await repo.logSet('old', set('o1', 1, 50));
        await repo.finish('old');
        await repo.start(draft('new', date: DateTime.utc(2026, 11, 24)));
        await repo.logSet('new', set('n1', 1, 55));
        await repo.logSet('new', set('n2', 2, 57.5));
        await repo.finish('new');
        await repo.start(draft('now', date: DateTime.utc(2026, 11, 25)));
        await repo.logSet('now', set('x', 1, 99));
        final last = await repo.lastSets('bench');
        expect(
          {for (final e in last.entries) e.key: e.value.kg},
          {1: 55.0, 2: 57.5},
        );
        expect(await repo.lastSets('squat'), isEmpty);
      },
    );

    test('sign-out wipes sessions and sets', () async {
      await repo.start(draft('s1'));
      await repo.logSet('s1', set('a', 1, 60));
      await LocalDataWiper(db).wipeUserData();
      expect(await db.select(db.workoutSessions).get(), isEmpty);
      expect(await db.select(db.sessionSets).get(), isEmpty);
    });

    test(
      'LOG-02 AC6 history is every finished set; Finish stores PRs',
      () async {
        await repo.start(draft('old'));
        await repo.logSet('old', set('o1', 1, 100, reps: 5));
        await repo.finish('old');
        expect((await repo.history('bench')).map((x) => x.kg), [100.0]);
        expect(
          (await db.select(db.sessionSets).getSingle()).isPr,
          isFalse,
          reason: 'first time: nothing to beat',
        );

        await repo.start(draft('new', date: DateTime.utc(2026, 11, 24)));
        await repo.logSet('new', set('n1', 1, 105, reps: 5));
        await repo.logSet('new', set('n2', 2, 95, reps: 5));
        expect(
          await repo.history('bench'),
          hasLength(1),
          reason: 'not running',
        );
        await repo.finish('new');
        final rows = await (db.select(
          db.sessionSets,
        )..where((r) => r.sessionId.equals('new'))).get();
        expect({for (final r in rows) r.id: r.isPr}, {'n1': true, 'n2': false});
      },
    );

    test(
      'LOG-03 AC6 the rest is kept with the workout; Finish clears it',
      () async {
        await repo.start(draft('s1'));
        final rest = startRest(DateTime.utc(2026, 11, 23, 10), 90, (
          rowId: 'r1',
          setNo: 2,
        ));
        await repo.setRest('s1', rest);
        expect((await repo.watchActive().first)!.rest, rest);
        await repo.setRest(
          's1',
          pauseRest(rest, DateTime.utc(2026, 11, 23, 10)),
        );
        expect((await repo.watchActive().first)!.rest!.pausedLeftMs, 90000);
        await repo.logSet('s1', set('a', 1, 60));
        await repo.finish('s1');
        final row = await db.select(db.workoutSessions).getSingle();
        expect(row.rest, isNull);
      },
    );

    test('LOG-03 AC3 rest and superset survive the workout copy', () async {
      await repo.start(
        draft('s1').copyWith(
          exercises: const [
            SessionExercise(
              id: 'r1',
              exerciseId: 'bench',
              name: 'Bench',
              restSec: 75,
              superset: 'A',
            ),
          ],
        ),
      );
      final row = (await repo.watchActive().first)!.exercises.single;
      expect((row.restSec, row.superset), (75, 'A'));
    });
  });

  group('LOG-05 summary reads', () {
    late DateTime clock;
    late DriftSessionRepository r;

    setUp(() {
      clock = DateTime.utc(2026, 11, 23, 10);
      r = DriftSessionRepository(db, days, now: () => clock);
    });

    // Starts at [start], logs [sets], finishes an hour later.
    Future<void> done(
      String id,
      DateTime start,
      List<LoggedSet> sets, {
      String? template = 'push',
    }) async {
      await r.start(
        draft(
          id,
          date: DateTime.utc(start.year, start.month, start.day),
        ).copyWith(startedAt: start, templateId: template),
      );
      for (final x in sets) {
        await r.logSet(id, x.copyWith(id: '$id-${x.id}'));
      }
      clock = start.add(const Duration(hours: 1));
      await r.finish(id);
    }

    test(
      'AC5 previous is the latest earlier one of the same template',
      () async {
        await done('a', DateTime.utc(2026, 11, 16, 9), [set('1', 1, 60)]);
        await done('b', DateTime.utc(2026, 11, 18, 9), [set('1', 1, 62.5)]);
        await done('x', DateTime.utc(2026, 11, 19, 9), [
          set('1', 1, 70),
        ], template: 'legs');
        await done('c', DateTime.utc(2026, 11, 20, 9), [set('1', 1, 65)]);
        final c = (await r.finished('c'))!;
        expect(c.endedAt, DateTime.utc(2026, 11, 20, 10));
        expect((await r.previousOf(c))!.id, 'b');
        expect((await r.previousOf(c))!.sets.single.kg, 62.5);
        expect(await r.previousOf((await r.finished('a'))!), isNull);
        expect(await r.previousOf(c.copyWith(templateId: null)), isNull);
      },
    );

    test('AC5 each exercise last earlier sets, from any workout', () async {
      await done('a', DateTime.utc(2026, 11, 16, 9), [
        set('1', 1, 60),
        set('2', 1, 0, row: 'r2', reps: 10),
      ]);
      await done('x', DateTime.utc(2026, 11, 19, 9), [
        set('1', 1, 70),
      ], template: 'legs');
      await done('c', DateTime.utc(2026, 11, 20, 9), [set('1', 1, 65)]);
      final c = (await r.finished('c'))!;
      final last = await r.lastBefore(['bench', 'dips', 'squat'], c.startedAt);
      expect(last['bench']!.single.kg, 70);
      expect(last['dips']!.single.reps, 10);
      expect(last.containsKey('squat'), isFalse);
    });

    test('AC8 finished workouts by date; in progress ones are not', () async {
      await done('a', DateTime.utc(2026, 11, 16, 9), [set('1', 1, 60)]);
      await r.start(draft('live', date: DateTime.utc(2026, 11, 16)));
      expect(await r.finishedOn(DateTime.utc(2026, 11, 16)), [
        (id: 'a', name: 'Push'),
      ]);
      expect(await r.finishedOn(DateTime.utc(2026, 11, 17)), isEmpty);
      expect(await r.finished('live'), isNull);
    });

    test(
      'AC6 AC9 NFR-10 the note rides in the queued create; later, one update each',
      () async {
        await done('a', DateTime.utc(2026, 11, 16, 9), [set('1', 1, 60)]);
        await r.setReview('a', note: '  Felt strong  ');
        expect((await r.finished('a'))!.note, 'Felt strong');
        Future<List<(String, OutboxOp)>> mine() async => [
          for (final e in await outbox())
            if (e.$1 == 'session') e,
        ];
        expect(await mine(), [('session', OutboxOp.create)]);

        // After the create has synced, each changed save is one update.
        await db.delete(db.outbox).go();
        await r.setReview('a', note: '   ');
        expect((await r.finished('a'))!.note, isNull);
        expect(await mine(), [('session', OutboxOp.update)]);
      },
    );

    test(
      'AC6 a note for an unfinished or unknown workout is ignored',
      () async {
        await r.start(draft('live'));
        await r.setReview('live', note: 'x');
        await r.setReview('nope', note: 'x');
        expect([
          for (final e in await outbox())
            if (e.$1 == 'session') e,
        ], isEmpty);
        expect((await db.select(db.workoutSessions).getSingle()).note, isNull);
      },
    );
  });

  test(
    'LOG-05 NFR-01 a summary loads in < 300 ms with 2 years of data',
    () async {
      // 4 workouts a week for 2 years, 6 exercises × 4 sets each.
      const exercises = ['bench', 'squat', 'row', 'press', 'curl', 'dips'];
      final rows = jsonEncode([
        for (final e in exercises)
          {
            'id': 'r-$e',
            'exerciseId': e,
            'name': e,
            'plannedSets': 4,
            'kind': 'reps',
            'repMin': 8,
            'repMax': 12,
            'seconds': 45,
            'targetKg': null,
            'bodyweight': false,
          },
      ]);
      await db.batch((b) {
        for (var i = 0; i < 416; i++) {
          final start = DateTime.utc(
            2024,
            11,
            25,
            9,
          ).add(Duration(days: i * 7 ~/ 4));
          final id = 'w$i';
          b.insert(
            db.workoutSessions,
            WorkoutSessionsCompanion.insert(
              id: Value(id),
              templateId: Value(['push', 'pull', 'legs', 'full'][i % 4]),
              name: 'W',
              exercises: rows,
              date: DateTime.utc(start.year, start.month, start.day),
              startedAt: start,
              endedAt: Value(start.add(const Duration(hours: 1))),
              updatedAt: start,
            ),
          );
          for (final e in exercises) {
            for (var n = 1; n <= 4; n++) {
              b.insert(
                db.sessionSets,
                SessionSetsCompanion.insert(
                  id: '$id-$e-$n',
                  sessionId: id,
                  rowId: 'r-$e',
                  exerciseId: e,
                  setNo: n,
                  kg: 60,
                  reps: const Value(8),
                  loggedAt: start.add(Duration(minutes: n)),
                  updatedAt: start,
                ),
              );
            }
          }
        }
      });
      final sw = Stopwatch()..start();
      final s = (await repo.finished('w415'))!;
      await repo.previousOf(s);
      await repo.lastBefore([
        for (final x in s.sets) x.exerciseId,
      ], s.startedAt);
      sw.stop();
      expect(s.sets, hasLength(24));
      expect(sw.elapsedMilliseconds, lessThan(300));
    },
  );

  group('EXL-01, EXL-02 exercise reads', () {
    late DateTime clock;
    late DriftSessionRepository r;

    setUp(() {
      clock = DateTime.utc(2026, 11, 23, 10);
      r = DriftSessionRepository(db, days, now: () => clock);
    });

    Future<void> done(String id, DateTime start, List<LoggedSet> sets) async {
      await r.start(
        draft(
          id,
          date: DateTime.utc(start.year, start.month, start.day),
        ).copyWith(startedAt: start),
      );
      for (final x in sets) {
        await r.logSet(id, x.copyWith(id: '$id-${x.id}'));
      }
      clock = start.add(const Duration(hours: 1));
      await r.finish(id);
    }

    test('EXL-01 AC1 recent exercises, most recently done first', () async {
      await done('a', DateTime.utc(2026, 11, 16, 9), [
        set('1', 1, 60),
        set('2', 1, 0, row: 'r2'),
      ]);
      await done('b', DateTime.utc(2026, 11, 18, 9), [set('1', 1, 62.5)]);
      await r.start(draft('live', date: DateTime.utc(2026, 11, 23)));
      await r.logSet('live', set('x', 1, 70, row: 'r2'));
      expect(await r.recentExerciseIds(), ['bench', 'dips']);
      expect(await r.recentExerciseIds(limit: 1), ['bench']);
    });

    test('EXL-02 edge a swapped row counts as what it was logged as', () async {
      await r.start(draft('a', date: DateTime.utc(2026, 11, 16)));
      await r.logSet('a', set('1', 1, 0, row: 'r2'));
      await r.setExercises('a', const [
        SessionExercise(id: 'r1', exerciseId: 'bench', name: 'Bench Press'),
        SessionExercise(id: 'r2', exerciseId: 'pullup', name: 'Pull-up'),
      ]);
      await r.finish('a');
      expect(await r.recentExerciseIds(), ['dips']);
      expect(await r.exerciseLog('dips'), hasLength(1));
      expect(await r.exerciseLog('pullup'), isEmpty);
    });

    test('EXL-01 AC1 the recent list re-emits after a finish', () async {
      final seen = <List<String>>[];
      final sub = r.watchRecentExerciseIds().listen(seen.add);
      addTearDown(sub.cancel);
      await pumpEventQueue();
      await done('a', DateTime.utc(2026, 11, 16, 9), [set('1', 1, 60)]);
      await pumpEventQueue();
      expect(seen.first, isEmpty);
      expect(seen.last, ['bench']);
    });

    test(
      'EXL-02 AC7 the last workouts with an exercise, newest first',
      () async {
        for (var i = 0; i < 7; i++) {
          await done('w$i', DateTime.utc(2026, 11, 2 + i, 9), [
            set('1', 1, 60.0 + i),
            set('2', 2, 50, reps: 10),
          ]);
        }
        await done('d', DateTime.utc(2026, 11, 20, 9), [
          set('1', 1, 0, row: 'r2'),
        ]);
        final log = await r.exerciseLog('bench');
        expect(log, hasLength(5));
        expect(log.first.date, DateTime.utc(2026, 11, 8));
        expect([for (final x in log.first.sets) x.kg], [66, 50]);
        expect(await r.exerciseLog('squat'), isEmpty);
      },
    );
  });

  group('PRG-01 progress reads', () {
    late DateTime clock;
    late DriftSessionRepository r;

    setUp(() {
      clock = DateTime.utc(2026, 11, 23, 10);
      r = DriftSessionRepository(db, days, now: () => clock);
    });

    Future<void> done(String id, DateTime start, List<LoggedSet> sets) async {
      await r.start(
        draft(
          id,
          date: DateTime.utc(start.year, start.month, start.day),
        ).copyWith(startedAt: start),
      );
      for (final x in sets) {
        await r.logSet(id, x.copyWith(id: '$id-${x.id}'));
      }
      clock = start.add(const Duration(hours: 1));
      await r.finish(id);
    }

    test('set counts per exercise; sets since a date; all of a log', () async {
      for (var i = 0; i < 7; i++) {
        await done('w$i', DateTime.utc(2026, 11, 2 + i, 9), [
          set('1', 1, 60.0 + i),
          set('2', 1, 0, row: 'r2'),
        ]);
      }
      await r.start(draft('live', date: DateTime.utc(2026, 11, 20)));
      await r.logSet('live', set('x', 1, 70));
      expect(await r.exerciseSetCounts(), {'bench': 7, 'dips': 7});
      final since = await r.finishedSetsSince(DateTime.utc(2026, 11, 7));
      expect(since, hasLength(4));
      expect(
        since.every((x) => !x.date.isBefore(DateTime.utc(2026, 11, 7))),
        isTrue,
      );
      expect(await r.finishedSetsSince(null), hasLength(14));
      expect(await r.exerciseLog('bench', limit: null), hasLength(7));
      // PRG-03: bounded before a date (Nov 7, 8 in; 9 out); the live
      // workout on the 20th never counts.
      final week = await r.finishedSetsSince(
        DateTime.utc(2026, 11, 7),
        before: DateTime.utc(2026, 11, 9),
      );
      expect({for (final x in week) x.date.day}, {7, 8});
      expect(
        await r.finishedSetsSince(
          DateTime.utc(2026, 11, 19),
          before: DateTime.utc(2026, 11, 21),
        ),
        isEmpty,
      );
    });

    test('a deleted workout is left out; a log since a date', () async {
      for (var i = 0; i < 3; i++) {
        await done('w$i', DateTime.utc(2026, 11, 2 + i, 9), [
          set('1', 1, 60.0 + i),
          set('2', 2, 62.0 + i),
        ]);
      }
      await done('gone', DateTime.utc(2026, 11, 10, 9), [set('1', 1, 99)]);
      await (db.update(db.workoutSessions)..where((s) => s.id.equals('gone')))
          .write(WorkoutSessionsCompanion(deletedAt: Value(clock)));

      expect(await r.exerciseSetCounts(), {'bench': 6});
      expect(await r.finishedSetsSince(null), hasLength(6));
      final all = await r.exerciseLog('bench', limit: null);
      expect([for (final e in all) e.date.day], [4, 3, 2]);
      expect([for (final x in all.first.sets) x.kg], unorderedEquals([62, 64]));
      final since = await r.exerciseLog(
        'bench',
        limit: null,
        since: DateTime.utc(2026, 11, 3),
      );
      expect([for (final e in since) e.date.day], [4, 3]);
    });
  });

  group('LOG-04 set kinds and notes', () {
    test('AC1 logged with a kind and failure, changed later', () async {
      await repo.start(draft('s1'));
      await repo.logSet('s1', set('w', 1, 40).copyWith(kind: SetKind.warmUp));
      await repo.logSet('s1', set('a', 2, 80).copyWith(toFailure: true));
      var sets = (await repo.watchActive().first)!.sets;
      expect(
        [for (final x in sets) (x.kind, x.toFailure)],
        [(SetKind.warmUp, false), (SetKind.working, true)],
      );
      await repo.markSet('a', kind: SetKind.drop, toFailure: false);
      sets = (await repo.watchActive().first)!.sets;
      expect((sets.last.kind, sets.last.toFailure), (SetKind.drop, false));
    });

    test('AC1 AC6 a row keeps its note and pending marks', () async {
      await repo.start(draft('s1'));
      final rows = (await repo.watchActive().first)!.exercises;
      await repo.setExercises('s1', [
        rows.first.copyWith(
          note: 'Left shoulder tight',
          marks: const {
            1: SetMark(kind: SetKind.warmUp),
            4: SetMark(toFailure: true),
          },
        ),
        rows.last,
      ]);
      final back = (await repo.watchActive().first)!.exercises;
      expect(back.first.note, 'Left shoulder tight');
      expect(back.first.marks, const {
        1: SetMark(kind: SetKind.warmUp),
        4: SetMark(toFailure: true),
      });
      expect(back.last.note, isNull);
      expect(back.last.marks, isEmpty);
    });

    test(
      'AC7 the note from the last finished workout, if it has one',
      () async {
        Future<void> finished(String id, DateTime day, String? note) async {
          final r = DriftSessionRepository(
            db,
            days,
            now: () => day.add(const Duration(hours: 10)),
          );
          await r.start(draft(id, date: day));
          final rows = (await r.watchActive().first)!.exercises;
          await r.setExercises(id, [
            rows.first.copyWith(note: note),
            rows.last,
          ]);
          await r.logSet(id, set('$id-1', 1, 80));
          await r.finish(id);
        }

        await finished('a', DateTime.utc(2026, 11, 2), 'Use the wide grip');
        await finished('b', DateTime.utc(2026, 11, 9), 'Elbows in');
        await finished('c', DateTime.utc(2026, 11, 16), null);
        // The last workout had none: an older note doesn't come back.
        expect(
          await repo.lastNotes(['bench', 'dips'], DateTime.utc(2026, 11, 23)),
          isEmpty,
        );
        expect(await repo.lastNotes(['bench'], DateTime.utc(2026, 11, 16)), {
          'bench': 'Elbows in',
        });
      },
    );

    test('edge a PR set turned warm-up is no PR at Finish; warm-ups only '
        'still finish the day', () async {
      final r1 = DriftSessionRepository(
        db,
        days,
        now: () => DateTime.utc(2026, 11, 16, 10),
      );
      await r1.start(draft('a', date: DateTime.utc(2026, 11, 16)));
      await r1.logSet('a', set('a1', 1, 80));
      await r1.finish('a');

      await repo.start(draft('b'));
      await repo.logSet('b', set('b1', 1, 100));
      await repo.markSet('b1', kind: SetKind.warmUp, toFailure: false);
      await repo.logSet('b', set('b2', 2, 40).copyWith(kind: SetKind.warmUp));
      await repo.finish('b');
      final done = await repo.finished('b');
      expect(done!.sets.where((x) => x.isPr), isEmpty);
      expect(
        (await days.watchSince('c1', mon).first).single.status,
        DayStatus.done,
      );
    });

    test(
      'AC9 rows and sets from before LOG-04 read as working, no notes',
      () async {
        await repo.start(draft('s1'));
        await db.customStatement(
          "UPDATE workout_sessions SET exercises = ? WHERE id = 's1'",
          [
            jsonEncode([
              {
                'id': 'r1',
                'exerciseId': 'bench',
                'name': 'Bench Press',
                'plannedSets': 3,
                'kind': 'reps',
                'repMin': 8,
                'repMax': 12,
                'seconds': 45,
                'targetKg': null,
                'bodyweight': false,
              },
            ]),
          ],
        );
        await repo.logSet('s1', set('a', 1, 80));
        await db.customStatement("UPDATE session_sets SET kind = 'old'");
        final s = (await repo.watchActive().first)!;
        expect(s.exercises.single.note, isNull);
        expect(s.exercises.single.marks, isEmpty);
        expect(
          (s.sets.single.kind, s.sets.single.toFailure),
          (SetKind.working, false),
        );
      },
    );
  });

  test(
    'UI-01 watchFinishedVersion changes on finish, not on logging',
    () async {
      final seen = <String>[];
      final sub = repo.watchFinishedVersion().listen(seen.add);
      await pumpEventQueue();
      await repo.start(draft('s1'));
      await repo.logSet('s1', set('a', 1, 60));
      await pumpEventQueue();
      expect(seen, hasLength(1));
      await repo.finish('s1');
      await pumpEventQueue();
      expect(seen, hasLength(2));
      await sub.cancel();
    },
  );
}
