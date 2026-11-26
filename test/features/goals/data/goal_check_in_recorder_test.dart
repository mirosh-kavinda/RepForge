import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/core/metrics/projection.dart';
import 'package:repforge/data/sync/restore.dart';
import 'package:repforge/features/goals/data/providers.dart';
import 'package:repforge/features/goals/domain/goal.dart';
import 'package:repforge/features/goals/domain/goal_check_in.dart';
import 'package:repforge/features/goals/domain/goal_rules.dart';

import '../../../helpers/app_overrides.dart';
import '../../logger/fake_session_repository.dart';
import '../fake_goal_check_in_repository.dart';
import '../fake_goal_repository.dart';
import 'goal_settler_test.dart' show bench, settle;

DateTime d(int month, int day) => DateTime.utc(2026, month, day);

Goal goal(String id, {DateTime? achievedAt, DateTime? createdAt}) => Goal(
  id: id,
  type: GoalType.strength,
  exerciseId: 'Bench_Press',
  startValue: 90,
  target: 140,
  deadline: DateTime.utc(2027, 6, 1),
  createdAt: createdAt ?? DateTime(2026, 10, 1, 9),
  achievedAt: achievedAt,
);

GoalCheckIn old(String goalId, DateTime week, DateTime projected) =>
    GoalCheckIn(
      id: 'old-$goalId-$week',
      goalId: goalId,
      week: week,
      value: 100,
      projection: OnTrack(projected),
      pace: Pace.onPace,
      createdAt: week.add(const Duration(days: 7)),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderContainer app({
    required FakeGoalRepository goals,
    required FakeGoalCheckInRepository checkIns,
    required DateTime now,
    RestoreState? restore,
  }) {
    // e1RM = kg × 7/6 at 5 reps; one workout a week, rising.
    final sessions = FakeSessionRepository()
      ..finishedList.addAll([
        for (var i = 0; i < 6; i++)
          bench('s$i', d(10, 14).add(Duration(days: 7 * i)), 90.0 + i),
        // Monday of this week: not part of last week's check-in.
        bench('mon', d(11, 23), 120),
      ]);
    final c = ProviderContainer(
      overrides: [
        ...signedInOverrides(
          goals: goals,
          checkIns: checkIns,
          sessions: sessions,
          restore: restore,
        ),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(c.dispose);
    c.listen(goalCheckInRecorderProvider, (_, _) {});
    return c;
  }

  group('GOL-02 check-in recorder', () {
    test('AC1 records last week once, as of its Sunday', () async {
      final checkIns = FakeGoalCheckInRepository();
      app(
        goals: FakeGoalRepository([goal('g')]),
        checkIns: checkIns,
        now: DateTime(2026, 11, 25, 7),
      );
      await settle();
      await settle();
      final c = checkIns.all.single;
      expect((c.goalId, c.week), ('g', d(11, 16)));
      expect(c.value, closeTo(95 * 7 / 6, 1e-9), reason: 'Nov 18, not Nov 23');
      expect(c.projection, isA<OnTrack>());
    });

    test('AC1 a week already recorded adds nothing', () async {
      final checkIns = FakeGoalCheckInRepository([
        old('g', d(11, 16), d(3, 1)),
      ]);
      app(
        goals: FakeGoalRepository([goal('g')]),
        checkIns: checkIns,
        now: DateTime(2026, 11, 25, 7),
      );
      await settle();
      expect(checkIns.all, hasLength(1));
    });

    test('SYN-02 none while a backup is offered or being restored', () async {
      for (final state in [RestoreState.offered, RestoreState.restoring]) {
        final checkIns = FakeGoalCheckInRepository();
        app(
          goals: FakeGoalRepository([goal('g')]),
          checkIns: checkIns,
          now: DateTime(2026, 11, 25, 7),
          restore: state,
        );
        await settle();
        await settle();
        expect(checkIns.all, isEmpty, reason: state.name);
      }
    });

    test('AC9 a deleted goal gets none', () async {
      final goals = FakeGoalRepository([goal('g')]);
      await goals.delete('g');
      final checkIns = FakeGoalCheckInRepository();
      app(goals: goals, checkIns: checkIns, now: DateTime(2026, 11, 25, 7));
      await settle();
      await settle();
      expect(checkIns.all, isEmpty);
    });

    test('AC9 achieved goals and edge new goals get none', () async {
      final checkIns = FakeGoalCheckInRepository();
      app(
        goals: FakeGoalRepository([
          goal('done', achievedAt: d(11, 10)),
          goal('new', createdAt: DateTime(2026, 11, 24, 9)),
        ]),
        checkIns: checkIns,
        now: DateTime(2026, 11, 25, 7),
      );
      await settle();
      await settle();
      expect(checkIns.all, isEmpty);
    });

    test('AC6 a goal that became drifting at last week is listed', () async {
      final checkIns = FakeGoalCheckInRepository([
        old('g', d(11, 9), d(1, 4).add(const Duration(days: 365))),
        GoalCheckIn(
          id: 'new',
          goalId: 'g',
          week: d(11, 16),
          value: 101,
          projection: OnTrack(DateTime.utc(2027, 2, 1)),
          pace: Pace.onPace,
          createdAt: DateTime(2026, 11, 23, 7),
        ),
        old('steady', d(11, 16), d(3, 1)),
      ]);
      final c = app(
        goals: FakeGoalRepository([goal('g'), goal('steady')]),
        checkIns: checkIns,
        now: DateTime(2026, 11, 25, 7),
      );
      final list = await c.read(goalsNewlyDriftingProvider.future);
      expect([for (final (g, ci) in list) (g.id, ci.id)], [('g', 'new')]);
      expect(c.read(goalDriftOfProvider('g')).value, isNotNull);
    });
  });
}
