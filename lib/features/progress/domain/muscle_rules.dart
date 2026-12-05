import '../../library/domain/exercise.dart';

// PRG-03 AC2, in this order (also the tie order).
enum MuscleGroup { chest, back, shoulders, arms, legs, core }

// Neck belongs to no group (edge).
MuscleGroup? groupOf(Muscle m) => switch (m) {
  Muscle.chest => MuscleGroup.chest,
  Muscle.lats ||
  Muscle.middleBack ||
  Muscle.lowerBack ||
  Muscle.traps => MuscleGroup.back,
  Muscle.shoulders => MuscleGroup.shoulders,
  Muscle.biceps || Muscle.triceps || Muscle.forearms => MuscleGroup.arms,
  Muscle.quadriceps ||
  Muscle.hamstrings ||
  Muscle.glutes ||
  Muscle.calves ||
  Muscle.adductors ||
  Muscle.abductors => MuscleGroup.legs,
  Muscle.abdominals => MuscleGroup.core,
  Muscle.neck => null,
};

typedef ExerciseMuscles = ({List<Muscle> primary, List<Muscle> secondary});

// AC1: 1 per set for each primary muscle, ½ for each secondary one that is
// not also primary. An exercise with no known muscles counts nowhere.
Map<Muscle, double> muscleSets(
  Iterable<String> setExerciseIds,
  Map<String, ExerciseMuscles> musclesOf,
) {
  final out = <Muscle, double>{};
  for (final id in setExerciseIds) {
    final m = musclesOf[id];
    if (m == null) continue;
    final primary = m.primary.toSet();
    for (final p in primary) {
      out[p] = (out[p] ?? 0) + 1;
    }
    for (final s in m.secondary.toSet().difference(primary)) {
      out[s] = (out[s] ?? 0) + 0.5;
    }
  }
  return out;
}

// AC2 (amended 2026-12-05): a set counts once per group: 1 when a primary
// muscle is in it, else ½ when a secondary one is. Summing muscles counted a
// squat set toward Legs two or three times.
Map<MuscleGroup, double> groupSets(
  Iterable<String> setExerciseIds,
  Map<String, ExerciseMuscles> musclesOf,
) {
  final out = {for (final g in MuscleGroup.values) g: 0.0};
  for (final id in setExerciseIds) {
    final m = musclesOf[id];
    if (m == null) continue;
    final primary = {for (final x in m.primary) ?groupOf(x)};
    final secondary = {
      for (final x in m.secondary) ?groupOf(x),
    }.difference(primary);
    for (final g in primary) {
      out[g] = out[g]! + 1;
    }
    for (final g in secondary) {
      out[g] = out[g]! + 0.5;
    }
  }
  return out;
}

typedef MuscleCounts = ({
  Map<Muscle, double> muscles,
  Map<MuscleGroup, double> groups,
});

const noMuscleCounts = (
  muscles: <Muscle, double>{},
  groups: <MuscleGroup, double>{},
);

// AC2: whole sets, ½ rounds up.
int displaySets(double sets) => (sets + 0.5).floor();

const setTarget = 10;

enum HeatStep { none, light, medium, full }

// AC5, on the unrounded count.
HeatStep heatStep(double sets) => switch (sets) {
  <= 0 => HeatStep.none,
  < 5 => HeatStep.light,
  < setTarget => HeatStep.medium,
  _ => HeatStep.full,
};

typedef GroupCount = ({MuscleGroup group, int sets});

// AC4: most sets first; ties keep the AC2 order.
List<GroupCount> rankedGroups(Map<MuscleGroup, double> groups) {
  final list = [
    for (final g in MuscleGroup.values)
      (group: g, sets: displaySets(groups[g] ?? 0)),
  ];
  // List.sort isn't stable; the index keeps ties in AC2 order.
  final indexed = list.indexed.toList()
    ..sort((a, b) {
      final bySets = b.$2.sets.compareTo(a.$2.sets);
      return bySets != 0 ? bySets : a.$1.compareTo(b.$1);
    });
  return [for (final (_, g) in indexed) g];
}

// AC5: the parts of "Most trained: Back 18 sets, Chest 16. Not trained: Core."
({List<GroupCount> top, List<MuscleGroup> untrained}) muscleSummary(
  List<GroupCount> ranked,
) => (
  top: ranked.where((g) => g.sets > 0).take(2).toList(),
  untrained: [
    for (final g in MuscleGroup.values)
      if (ranked.firstWhere((r) => r.group == g).sets == 0) g,
  ],
);

sealed class FocusTip {
  const FocusTip();
}

// "Of the groups you trained, Shoulders got 8 sets, under 10. Add 2 sets next
// week."
class FocusUnder extends FocusTip {
  const FocusUnder(this.group, this.sets);

  final MuscleGroup group;
  final int sets;
  int get add => setTarget - sets;
}

// "Every trained group got 10+ sets."
class FocusAllMet extends FocusTip {
  const FocusAllMet();
}

// AC6, AC7: the trained group furthest under 10; untrained never named.
FocusTip? focusTip(List<GroupCount> ranked) {
  final trained = [
    for (final g in MuscleGroup.values) ranked.firstWhere((r) => r.group == g),
  ].where((g) => g.sets > 0).toList();
  if (trained.isEmpty) return null;
  final under = trained.where((g) => g.sets < setTarget).toList();
  if (under.isEmpty) return const FocusAllMet();
  final low = under.reduce((a, b) => b.sets < a.sets ? b : a);
  return FocusUnder(low.group, low.sets);
}
