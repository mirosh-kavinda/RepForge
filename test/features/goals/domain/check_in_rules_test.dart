import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/core/metrics/projection.dart';
import 'package:repforge/features/goals/domain/check_in_rules.dart';
import 'package:repforge/features/goals/domain/goal.dart';
import 'package:repforge/features/goals/domain/goal_check_in.dart';
import 'package:repforge/features/goals/domain/goal_rules.dart';

DateTime d(int month, int day, [int year = 2026]) =>
    DateTime.utc(year, month, day);

Goal goal({
  String id = 'g',
  DateTime? createdAt,
  DateTime? deadline,
  DateTime? achievedAt,
  double target = 110,
}) => Goal(
  id: id,
  type: GoalType.strength,
  exerciseId: 'Bench_Press',
  startValue: 90,
  target: target,
  deadline: deadline,
  createdAt: createdAt ?? DateTime(2026, 10, 1, 12),
  achievedAt: achievedAt,
);

GoalCheckIn ci(
  DateTime week, {
  DateTime? projected,
  Pace? pace,
  double? value = 95,
  Projection? projection,
}) => GoalCheckIn(
  id: 'id-$week',
  goalId: 'g',
  week: week,
  value: value,
  projection:
      projection ??
      (projected == null ? const NotEnoughData() : OnTrack(projected)),
  pace: pace,
  createdAt: week.add(const Duration(days: 7)),
);

// Rising 1 kg a week, every Wednesday.
List<Measurement> weekly(DateTime from, int weeks, {double start = 90}) => [
  for (var i = 0; i < weeks; i++)
    Measurement(from.add(Duration(days: 7 * i)), start + i),
];

void main() {
  final now = DateTime.utc(2026, 11, 23, 9);
  var n = 0;
  String id() => 'new-${n++}';

  group('GOL-02 check-in rules', () {
    test('AC1 the week just ended, whatever day the app first runs', () {
      expect(checkInWeek(d(11, 23)), d(11, 16)); // Monday
      expect(checkInWeek(d(11, 26)), d(11, 16)); // Thursday
      expect(checkInWeek(d(11, 29)), d(11, 16)); // Sunday
      expect(checkInWeek(d(11, 30)), d(11, 23));
    });

    test('AC1 frozen at the end of Sunday: later data is left out', () {
      final g = goal(deadline: d(3, 1, 2027));
      final history = [
        ...weekly(d(10, 7), 7), // 90..96, last on Wed 18 Nov
        Measurement(d(11, 23), 120), // Monday: next week
      ];
      final c = checkInFor(g, history, d(11, 16), id: 'x', now: now);
      expect(c.value, 96);
      expect(c.week, d(11, 16));
      expect(c.projection, isA<OnTrack>());
      expect(
        c.projection,
        goalStatus(g, history.take(7).toList(), d(11, 22)).projection,
      );
      expect(c.pace, Pace.onPace);
      expect(c.createdAt, now);
    });

    test('AC1 no data yet: no value, not enough data, no pace', () {
      final c = checkInFor(goal(), const [], d(11, 16), id: 'x', now: now);
      expect(c.value, null);
      expect(c.projection, isA<NotEnoughData>());
      expect(c.pace, null);
    });

    test('AC1 one per goal per week; missed weeks are not filled in', () {
      final goals = [goal(id: 'a'), goal(id: 'b')];
      final histories = {'a': weekly(d(10, 7), 3), 'b': weekly(d(10, 7), 3)};
      final due = dueCheckIns(
        goals: goals,
        existing: {
          'a': [ci(d(11, 16))],
          'b': [ci(d(10, 26))],
        },
        histories: histories,
        today: d(11, 25),
        now: now,
        newId: id,
      );
      expect([for (final c in due) (c.goalId, c.week)], [('b', d(11, 16))]);
    });

    test('edge a goal made this week waits for next Monday', () {
      final due = dueCheckIns(
        goals: [goal(createdAt: DateTime(2026, 11, 23, 8))],
        existing: const {},
        histories: {'g': const []},
        today: d(11, 24),
        now: now,
        newId: id,
      );
      expect(due, isEmpty);
      final next = dueCheckIns(
        goals: [goal(createdAt: DateTime(2026, 11, 19, 8))],
        existing: const {},
        histories: {'g': const []},
        today: d(11, 24),
        now: now,
        newId: id,
      );
      expect(next.single.week, d(11, 16));
    });

    test('AC9 achieved goals get none; missing history waits', () {
      final due = dueCheckIns(
        goals: [
          goal(id: 'done', achievedAt: d(11, 10)),
          goal(id: 'loading'),
        ],
        existing: const {},
        histories: {'done': const []},
        today: d(11, 24),
        now: now,
        newId: id,
      );
      expect(due, isEmpty);
    });

    test('AC4 (a) projected 14 or more days later', () {
      final older = ci(d(11, 9), projected: d(1, 4, 2027));
      expect(drift(older, ci(d(11, 16), projected: d(1, 17, 2027))), null);
      expect(
        drift(older, ci(d(11, 16), projected: d(1, 18, 2027))),
        const DriftLater(2),
      );
      expect(
        drift(older, ci(d(11, 16), projected: d(1, 25, 2027))),
        const DriftLater(3),
      );
      // Earlier is never drift.
      expect(drift(older, ci(d(11, 16), projected: d(12, 1))), null);
    });

    test('AC4 (b) On pace to Behind; edges without a date', () {
      final onPace = ci(d(11, 9), projected: d(1, 4, 2027), pace: Pace.onPace);
      // The newer has no date: (a) can't apply, (b) can.
      final behind = ci(
        d(11, 16),
        projection: const NotOnTrack(),
        pace: Pace.behind,
      );
      expect(drift(onPace, behind), const FellBehind());
      expect(drift(ci(d(11, 9), pace: Pace.behind), behind), null);
      expect(drift(onPace, ci(d(11, 16), pace: Pace.deadlinePassed)), null);
      // No deadline: no pace, only (a).
      expect(drift(ci(d(11, 9)), ci(d(11, 16))), null);
    });

    test('AC4 from the two latest; stays until a check-in clears it', () {
      final a = ci(d(11, 2), projected: d(1, 4, 2027));
      final b = ci(d(11, 9), projected: d(1, 25, 2027));
      final c = ci(d(11, 16), projected: d(1, 26, 2027));
      expect(driftOf([a]), null);
      expect(driftOf([b, a]), const DriftLater(3));
      expect(driftOf([c, b, a]), null);
    });

    test('AC6 becomes drifting only when the pair before did not', () {
      final a = ci(d(11, 2), projected: d(1, 4, 2027));
      final b = ci(d(11, 9), projected: d(1, 25, 2027));
      final c = ci(d(11, 16), projected: d(2, 15, 2027));
      expect(becameDrifting([b, a]), isTrue);
      expect(becameDrifting([c, b, a]), isFalse); // still drifting
      expect(becameDrifting([a]), isFalse);
    });

    test('AC3 change since the latest check-in', () {
      expect(changeSince(97, [ci(d(11, 16), value: 95)]), 2);
      expect(
        changeSince(94.4, [ci(d(11, 16), value: 95)]),
        closeTo(-0.6, 1e-9),
      );
      expect(changeSince(95, const []), null);
      expect(changeSince(null, [ci(d(11, 16))]), null);
      expect(changeSince(95, [ci(d(11, 16), value: null)]), null);
    });
  });
}
