import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/core/metrics/strength.dart' as metrics;
import 'package:repforge/features/logger/domain/set_kinds.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';

LoggedSet s(SetKind kind, {double kg = 100, int? reps = 5, int n = 1}) =>
    LoggedSet(
      id: '$kind$n',
      rowId: 'r',
      exerciseId: 'bench',
      setNo: n,
      kg: kg,
      reps: reps,
      kind: kind,
    );

void main() {
  group('LOG-04 set kinds', () {
    test('AC3 warm-ups count for nothing', () {
      final w = s(SetKind.warmUp);
      expect(metrics.volume([forVolume(w)!]), 0);
      expect(metrics.e1rm(forStrength(w)!), isNull);
      expect(countsForMuscles(w), isFalse);
    });

    test('AC4 drop sets count in volume and muscles, not strength', () {
      final d = s(SetKind.drop);
      expect(metrics.volume([forVolume(d)!]), 500);
      expect(metrics.e1rm(forStrength(d)!), isNull);
      expect(countsForMuscles(d), isTrue);
    });

    test('working sets count everywhere; timed sets have no metric', () {
      final x = s(SetKind.working);
      expect(metrics.volume([forVolume(x)!]), 500);
      expect(metrics.e1rm(forStrength(x)!), closeTo(116.67, 0.01));
      expect(countsForMuscles(x), isTrue);
      expect(forVolume(s(SetKind.working, reps: null)), isNull);
    });

    test('AC2 warm-ups number W1, W2; the others 1, 2 in order', () {
      const kinds = [
        SetKind.warmUp,
        SetKind.warmUp,
        SetKind.working,
        SetKind.working,
        SetKind.drop,
      ];
      expect(
        [for (var i = 0; i < kinds.length; i++) setNumber(kinds, i)],
        [
          (warmUp: true, n: 1),
          (warmUp: true, n: 2),
          (warmUp: false, n: 1),
          (warmUp: false, n: 2),
          (warmUp: false, n: 3),
        ],
      );
    });

    test('AC1 AC5 a mark wins, else last time\'s kind, never its failure', () {
      const row = SessionExercise(
        id: 'r',
        exerciseId: 'bench',
        name: 'Bench',
        marks: {2: SetMark(kind: SetKind.drop, toFailure: true)},
      );
      final last = {
        1: s(SetKind.warmUp).copyWith(toFailure: true),
        2: s(SetKind.working, n: 2),
      };
      expect(plannedMark(row, 1, last), const SetMark(kind: SetKind.warmUp));
      expect(
        plannedMark(row, 2, last),
        const SetMark(kind: SetKind.drop, toFailure: true),
      );
      expect(plannedMark(row, 3, last), const SetMark());
    });
  });
}
