import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/core/metrics/adherence.dart' as m;
import 'package:repforge/features/body/domain/body_snapshot.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/notifications/domain/week_report.dart';
import 'package:repforge/features/progress/domain/adherence_rules.dart';
import 'package:repforge/features/progress/domain/progress_rules.dart';

// Mon 16 – Sun 22 Nov 2026 is the week; Mon 9 – Sun 15 the one before.
DateTime d(int day) => DateTime.utc(2026, 11, day);

DatedStatus st(int day, m.DayStatus s) =>
    (date: d(day), status: s, workoutId: null);

DatedSet set(int day, double kg, int reps, {bool pr = false}) => (
  date: d(day),
  set: LoggedSet(
    id: 's$day-$kg',
    rowId: 'r',
    exerciseId: 'bench',
    setNo: 1,
    kg: kg,
    reps: reps,
    isPr: pr,
  ),
);

void main() {
  group('NTF-01 week report', () {
    final history = [
      st(12, m.DayStatus.done),
      st(13, m.DayStatus.rest),
      st(16, m.DayStatus.done),
      st(17, m.DayStatus.done),
      st(18, m.DayStatus.rest),
      st(19, m.DayStatus.missed),
      st(20, m.DayStatus.done),
      st(21, m.DayStatus.rest),
      st(22, m.DayStatus.done),
      st(23, m.DayStatus.done),
    ];

    test('AC2 AC3 done of planned, volume and change, PRs, streak', () {
      final r = weekReport(
        weekOf: d(19),
        history: history,
        sets: [
          set(12, 100, 10), // week before: 1000
          set(16, 100, 5),
          set(17, 50, 10, pr: true),
          set(22, 100, 5, pr: true), // week: 1500
          set(23, 200, 10), // next week
        ],
        snapshots: const [],
      );
      expect(r.start, d(16));
      expect(r.end, d(22));
      expect((r.done, r.planned, r.prs), (4, 5, 2));
      expect(r.volumeKg, 1500);
      expect(r.volumeChangePct, 50);
      // Missed on the 19th; 20, 21, 22 since.
      expect(r.streak, 3);
      expect(r.isEmpty, isFalse);
    });

    test('AC2 days still to come count as planned', () {
      final r = weekReport(
        weekOf: d(16),
        history: [st(16, m.DayStatus.done), st(17, m.DayStatus.pending)],
        stillPlanned: [d(17), d(19), d(24)],
        sets: const [],
        snapshots: const [],
      );
      expect((r.done, r.planned), (1, 3));
    });

    test('edge no cycle: workouts done still count', () {
      final r = weekReport(
        weekOf: d(16),
        history: const [],
        sets: [set(16, 100, 5), set(16, 50, 5), set(18, 80, 5)],
        snapshots: const [],
      );
      expect((r.done, r.planned, r.isEmpty), (2, 2, false));
      expect(r.volumeKg, 1150);
    });

    test('AC2 a week with nothing planned or done is empty', () {
      final r = weekReport(
        weekOf: d(30),
        history: history,
        sets: const [],
        snapshots: const [],
      );
      expect(r.isEmpty, isTrue);
      expect(r.volumeChangePct, isNull);
    });

    test('AC3 weight change vs the last weight before the week', () {
      final r = weekReport(
        weekOf: d(16),
        history: history,
        sets: const [],
        snapshots: [
          BodySnapshot(id: 'a', date: d(10), weightKg: 82),
          BodySnapshot(id: 'b', date: d(18), weightKg: 81.5),
          BodySnapshot(id: 'c', date: d(21), weightKg: 81),
          BodySnapshot(id: 'later', date: d(25), weightKg: 79),
        ],
      );
      expect(r.weightChangeKg, -1);
    });

    test('AC3 no weight logged that week, no change shown', () {
      final r = weekReport(
        weekOf: d(16),
        history: history,
        sets: const [],
        snapshots: [BodySnapshot(id: 'a', date: d(10), weightKg: 82)],
      );
      expect(r.weightChangeKg, isNull);
      final only = weekReport(
        weekOf: d(16),
        history: history,
        sets: const [],
        snapshots: [BodySnapshot(id: 'b', date: d(18), weightKg: 81)],
      );
      expect(only.weightChangeKg, isNull);
    });
  });
}
