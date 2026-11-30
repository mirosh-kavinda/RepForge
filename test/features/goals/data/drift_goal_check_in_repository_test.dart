import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/core/metrics/projection.dart';
import 'package:repforge/data/local/app_database.dart';
import 'package:repforge/data/local/local_data_wiper.dart';
import 'package:repforge/features/goals/data/drift_goal_check_in_repository.dart';
import 'package:repforge/features/goals/data/drift_goal_repository.dart';
import 'package:repforge/features/goals/domain/goal_check_in.dart';
import 'package:repforge/features/goals/domain/goal_rules.dart';

import 'drift_goal_repository_test.dart' show goal;

GoalCheckIn checkIn(
  String id,
  String goalId,
  DateTime week, {
  double? value = 95,
  Projection projection = const NotEnoughData(),
  Pace? pace,
  DateTime? createdAt,
}) => GoalCheckIn(
  id: id,
  goalId: goalId,
  week: week,
  value: value,
  projection: projection,
  pace: pace,
  createdAt: createdAt ?? week.add(const Duration(days: 7, hours: 8)),
);

void main() {
  late AppDatabase db;
  late DriftGoalCheckInRepository repo;
  final w1 = DateTime.utc(2026, 11, 9);
  final w2 = DateTime.utc(2026, 11, 16);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftGoalCheckInRepository(
      db,
      now: () => DateTime.utc(2026, 11, 23, 9),
    );
  });
  tearDown(() => db.close());

  group('GOL-02 check-in repository', () {
    test(
      'AC1 AC10 stored with every field, queued as one create each',
      () async {
        final a = checkIn(
          'c1',
          'g',
          w1,
          projection: OnTrack(DateTime.utc(2027, 1, 4)),
          pace: Pace.onPace,
        );
        final b = checkIn(
          'c2',
          'g',
          w2,
          value: null,
          projection: const NotOnTrack(),
          pace: Pace.behind,
        );
        final c = checkIn('c3', 'h', w2);
        await repo.record([a, b, c]);
        expect(await repo.watchFor('g').first, [b, a]);
        expect(await repo.watchAll().first, {
          'g': [b, a],
          'h': [c],
        });
        final out = [
          for (final r in await db.select(db.outbox).get())
            '${r.entity}:${r.op.name}:${r.entityId}',
        ];
        expect(out, [
          'goalCheckIn:create:c1',
          'goalCheckIn:create:c2',
          'goalCheckIn:create:c3',
        ]);
      },
    );

    test('AC1 the same week from another phone: earliest counts', () async {
      await repo.record([
        checkIn(
          'late',
          'g',
          w1,
          value: 99,
          createdAt: DateTime.utc(2026, 11, 17, 9),
        ),
      ]);
      // As a sync pull writes it.
      await db
          .into(db.goalCheckIns)
          .insert(
            GoalCheckInsCompanion.insert(
              id: const Value('early'),
              goalId: 'g',
              week: w1,
              value: const Value(96),
              createdAt: DateTime.utc(2026, 11, 16, 7),
              updatedAt: DateTime.utc(2026, 11, 16, 7),
            ),
          );
      expect([for (final c in await repo.watchFor('g').first) c.id], ['early']);
    });

    test('AC1 NFR-10 recording a week again adds nothing', () async {
      await repo.record([checkIn('c1', 'g', w1)]);
      await repo.record([checkIn('c2', 'g', w1), checkIn('c3', 'g', w2)]);
      expect(
        [for (final c in await repo.watchFor('g').first) c.id],
        ['c3', 'c1'],
      );
      expect(await db.select(db.outbox).get(), hasLength(2));
    });

    test('AC9 deleting the goal keeps its check-ins', () async {
      final goals = DriftGoalRepository(db);
      await goals.save(goal('g'));
      await repo.record([checkIn('c1', 'g', w1)]);
      await goals.delete('g');
      expect(await repo.watchFor('g').first, hasLength(1));
      await goals.restore('g');
      expect(await repo.watchFor('g').first, hasLength(1));
    });

    test('edge sign-out clears check-ins', () async {
      await repo.record([checkIn('c1', 'g', w1)]);
      await LocalDataWiper(db).wipeUserData();
      expect(await db.select(db.goalCheckIns).get(), isEmpty);
    });
  });
}
