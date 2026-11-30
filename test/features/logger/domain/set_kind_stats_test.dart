import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/features/goals/domain/goal_rules.dart';
import 'package:repforge/features/logger/domain/summary.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/notifications/domain/week_report.dart';
import 'package:repforge/features/progress/domain/progress_rules.dart';

DateTime d(int day) => DateTime.utc(2026, 11, day);

var _n = 0;
LoggedSet s(double kg, int reps, [SetKind kind = SetKind.working]) => LoggedSet(
  id: 'x${_n++}',
  rowId: 'r',
  exerciseId: 'bench',
  setNo: _n,
  kg: kg,
  reps: reps,
  kind: kind,
);

// 100 × 5 working (500), 60 × 10 warm-up (600), 80 × 5 drop (400).
List<LoggedSet> mixed() => [
  s(60, 10, SetKind.warmUp),
  s(100, 5),
  s(80, 5, SetKind.drop),
];

void main() {
  group('LOG-04 every stat', () {
    test('AC3 AC4 workout summary volume: working + drop', () {
      final w = WorkoutSession(
        id: 'w',
        name: 'Push',
        exercises: const [
          SessionExercise(id: 'r', exerciseId: 'bench', name: 'Bench'),
        ],
        date: d(23),
        startedAt: d(23),
        endedAt: d(23).add(const Duration(hours: 1)),
        sets: mixed(),
      );
      expect(buildSummary(w).volumeKg, 900);
    });

    test('AC3 reps and time totals leave warm-ups out', () {
      LoggedSet dip(int reps, [SetKind k = SetKind.working]) =>
          s(0, reps, k).copyWith(rowId: 'd', exerciseId: 'dips');
      final w = WorkoutSession(
        id: 'w',
        name: 'Push',
        exercises: const [
          SessionExercise(id: 'd', exerciseId: 'dips', name: 'Dips'),
        ],
        date: d(23),
        startedAt: d(23),
        sets: [dip(5, SetKind.warmUp), dip(10), dip(8, SetKind.drop)],
      );
      expect(buildSummary(w).exercises.single.amount, 18);
    });

    test('edge only warm-ups: no volume, still a workout', () {
      final w = WorkoutSession(
        id: 'w',
        name: 'Push',
        exercises: const [
          SessionExercise(id: 'r', exerciseId: 'bench', name: 'Bench'),
        ],
        date: d(23),
        startedAt: d(23),
        sets: [s(40, 10, SetKind.warmUp)],
      );
      final sum = buildSummary(w);
      expect(sum.volumeKg, isNull);
      expect(sum.setCount, 1);
    });

    test('AC3 AC4 goal and chart e1RM: working sets only', () {
      final log = [
        (date: d(16), sets: mixed()),
        (date: d(9), sets: [s(150, 5, SetKind.drop)]),
      ];
      final h = strengthHistory(log);
      expect(h.single.date, d(16));
      expect(h.single.value, closeTo(100 * (1 + 5 / 30), 1e-9));
      final series = strengthSeries(log, null);
      expect(series.points.single.value, h.single.value);
      expect(series.bestSet!.kg, 100);
    });

    test('AC3 AC4 weekly volume and the weekly report: working + drop', () {
      final sets = [for (final x in mixed()) (date: d(17), set: x)];
      expect(weeklyVolume(sets, d(16), d(22)).single.value, 900);
      final r = weekReport(
        weekOf: d(16),
        history: const [],
        sets: sets,
        snapshots: const [],
      );
      expect(r.volumeKg, 900);
    });
  });
}
