import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/features/library/domain/exercise.dart';
import 'package:repforge/features/progress/domain/muscle_rules.dart';

const bench = (
  primary: [Muscle.chest],
  secondary: [Muscle.triceps, Muscle.shoulders],
);
const squat = (
  primary: [Muscle.quadriceps],
  secondary: [Muscle.glutes, Muscle.hamstrings],
);
const row = (
  primary: [Muscle.middleBack],
  secondary: [Muscle.biceps, Muscle.lats],
);

Map<MuscleGroup, double> groups(Map<String, int> setsPerExercise) {
  final muscles = {'bench': bench, 'squat': squat, 'row': row};
  return groupSets([
    for (final MapEntry(:key, :value) in setsPerExercise.entries)
      for (var i = 0; i < value; i++) key,
  ], muscles);
}

void main() {
  group('PRG-03 AC1 counting', () {
    test('primary 1, secondary ½ per set', () {
      final m = muscleSets(['bench', 'bench', 'bench'], {'bench': bench});
      expect(m, {Muscle.chest: 3, Muscle.triceps: 1.5, Muscle.shoulders: 1.5});
    });

    test(
      'edge: a muscle both primary and secondary counts once, as primary',
      () {
        final m = muscleSets(
          ['x'],
          {
            'x': (
              primary: [Muscle.chest],
              secondary: [Muscle.chest, Muscle.triceps],
            ),
          },
        );
        expect(m, {Muscle.chest: 1, Muscle.triceps: 0.5});
      },
    );

    test('edge: unknown or muscle-less exercises count nowhere', () {
      final m = muscleSets(
        ['gone', 'empty'],
        {'empty': (primary: const <Muscle>[], secondary: const <Muscle>[])},
      );
      expect(m, isEmpty);
    });
  });

  group('PRG-03 AC2 groups', () {
    test('a set counts once per group; neck belongs to none', () {
      // Row: middle back primary, lats secondary (same group), biceps ½.
      final g = groupSets(
        ['row', 'row', 'neck'],
        {
          'row': row,
          'neck': (primary: const [Muscle.neck], secondary: const <Muscle>[]),
        },
      );
      expect(g[MuscleGroup.back], 2);
      expect(g[MuscleGroup.arms], 1);
      expect(g.values.fold(0.0, (a, b) => a + b), 3);
      expect(groupOf(Muscle.neck), isNull);
    });

    test('every muscle but neck has a group', () {
      for (final m in Muscle.values) {
        expect(groupOf(m) == null, m == Muscle.neck, reason: m.name);
      }
    });

    test('½ rounds up', () {
      expect(displaySets(7.5), 8);
      expect(displaySets(7.4), 7);
      expect(displaySets(0.5), 1);
      expect(displaySets(0), 0);
    });
  });

  group('PRG-03 AC4 order', () {
    test('ranks by rounded sets, ties keep AC2 order', () {
      // chest 4; legs 4 (once per set); arms ½·4 = 2; shoulders 2.
      final r = rankedGroups(groups({'bench': 4, 'squat': 4}));
      expect(
        [for (final g in r) (g.group, g.sets)],
        [
          (MuscleGroup.chest, 4),
          (MuscleGroup.legs, 4),
          (MuscleGroup.shoulders, 2),
          (MuscleGroup.arms, 2),
          (MuscleGroup.back, 0),
          (MuscleGroup.core, 0),
        ],
      );
    });
  });

  group('PRG-03 AC5 heat and summary', () {
    test('four steps on the unrounded count', () {
      expect(heatStep(0), HeatStep.none);
      expect(heatStep(0.5), HeatStep.light);
      expect(heatStep(4.5), HeatStep.light);
      expect(heatStep(5), HeatStep.medium);
      expect(heatStep(9.5), HeatStep.medium);
      expect(heatStep(10), HeatStep.full);
    });

    test('top two trained and the untrained groups', () {
      final s = muscleSummary(rankedGroups(groups({'bench': 4, 'squat': 4})));
      expect(s.top.map((g) => g.group), [MuscleGroup.legs, MuscleGroup.chest]);
      expect(s.untrained, [MuscleGroup.back, MuscleGroup.core]);
    });
  });

  group('PRG-03 AC6 AC7 focus tip', () {
    test('the trained group furthest under 10', () {
      final tip = focusTip(rankedGroups(groups({'bench': 12, 'squat': 12})));
      // chest 12, legs 24, shoulders 6, arms 6: a tie, shoulders first (AC2).
      expect(tip, isA<FocusUnder>());
      final u = tip! as FocusUnder;
      expect(u.group, MuscleGroup.shoulders);
      expect(u.sets, 6);
      expect(u.add, 4);
    });

    test('untrained groups are never named; all trained at 10+', () {
      final tip = focusTip(rankedGroups(groups({'row': 10})));
      // back 10 + 5 (lats ½) = 15, arms 5 (biceps ½).
      expect((tip! as FocusUnder).group, MuscleGroup.arms);
      expect(
        focusTip(rankedGroups({MuscleGroup.back: 12, MuscleGroup.chest: 10})),
        isA<FocusAllMet>(),
      );
    });

    test('nothing trained, no tip', () {
      expect(focusTip(rankedGroups(const {})), isNull);
    });
  });
}
