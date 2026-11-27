import '../../../core/metrics/units.dart';

// One stored record as plain values (String, num, bool, DateTime, nested
// List / Map), keyed as the database names its fields. Plain, so it can be
// sent to a worker isolate.
typedef Rec = Map<String, Object?>;

// SYN-03: everything an export holds, live records only.
class ExportData {
  const ExportData({
    this.units = UnitSystem.metric,
    this.profile,
    this.workouts = const [],
    this.bodySnapshots = const [],
    this.goals = const [],
    this.goalCheckIns = const [],
    this.workoutTemplates = const [],
    this.cycles = const [],
    this.cycleDays = const [],
    this.customExercises = const [],
    this.exerciseNames = const {},
    this.templateNames = const {},
  });

  final UnitSystem units;
  final Rec? profile;
  // Finished workouts, each with its `sets`.
  final List<Rec> workouts;
  final List<Rec> bodySnapshots;
  final List<Rec> goals;
  final List<Rec> goalCheckIns;
  final List<Rec> workoutTemplates;
  final List<Rec> cycles;
  final List<Rec> cycleDays;
  final List<Rec> customExercises;
  // Catalog and custom exercises, deleted ones included (edge).
  final Map<String, String> exerciseNames;
  final Map<String, String> templateNames;
}
