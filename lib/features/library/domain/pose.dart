import 'exercise.dart';

// UI-01 AC2: the 15 drawn poses.
enum Pose {
  squat,
  bench,
  deadlift,
  rdl,
  curl,
  press,
  pullup,
  row,
  lunge,
  legPress,
  fly,
  plank,
  stretch,
  run,
  dip,
}

// First match wins, so the narrower name comes first.
final _byName = <(RegExp, Pose)>[
  (RegExp(r'stretch|smr|foam roll'), Pose.stretch),
  (RegExp('romanian|stiff.?leg|good morning'), Pose.rdl),
  (RegExp('leg press|hack squat'), Pose.legPress),
  (RegExp('lunge|step.?up|split squat'), Pose.lunge),
  (RegExp('upright row|lateral raise|front raise'), Pose.press),
  (RegExp(r'\brow(s|ing)?\b'), Pose.row),
  (RegExp('squat'), Pose.squat),
  (RegExp('deadlift|clean|snatch'), Pose.deadlift),
  (RegExp(r'\bfly|\bflye|cable crossover|pec deck|butterfly'), Pose.fly),
  (RegExp(r'\bdips?\b'), Pose.dip),
  (RegExp('pull.?up|chin.?up|pull.?down|hanging'), Pose.pullup),
  (RegExp('leg curl|hamstring curl|leg extension'), Pose.legPress),
  (RegExp('handstand'), Pose.press),
  (RegExp('bench press|chest press|push.?up|floor press'), Pose.bench),
  (RegExp('lower back curl'), Pose.plank),
  (RegExp('curl'), Pose.curl),
  (
    RegExp('shoulder press|military press|overhead press|push press'),
    Pose.press,
  ),
  (RegExp('plank|crunch|sit.?up'), Pose.plank),
  (RegExp(r'^running|jog|treadmill|trail'), Pose.run),
];

Pose poseOf(Exercise e) {
  final name = e.name.toLowerCase();
  for (final (pattern, pose) in _byName) {
    if (pattern.hasMatch(name)) return pose;
  }
  if (e.category == ExerciseCategory.stretching) return Pose.stretch;
  if (e.category == ExerciseCategory.cardio) return Pose.run;
  return switch (e.primaryMuscles.firstOrNull) {
    Muscle.chest => e.mechanic == Mechanic.isolation ? Pose.fly : Pose.bench,
    Muscle.shoulders || Muscle.neck => Pose.press,
    Muscle.triceps => Pose.dip,
    Muscle.biceps || Muscle.forearms => Pose.curl,
    Muscle.lats => Pose.pullup,
    Muscle.middleBack || Muscle.traps => Pose.row,
    Muscle.lowerBack => Pose.deadlift,
    Muscle.abdominals => Pose.plank,
    Muscle.quadriceps => Pose.squat,
    Muscle.hamstrings || Muscle.glutes => Pose.rdl,
    Muscle.adductors || Muscle.abductors => Pose.lunge,
    Muscle.calves => Pose.legPress,
    null => Pose.squat,
  };
}
