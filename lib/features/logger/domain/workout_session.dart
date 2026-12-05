import 'package:freezed_annotation/freezed_annotation.dart';

import '../../workout/domain/workout_template.dart';

part 'workout_session.freezed.dart';

// LOG-04: warm-ups count nowhere; drop sets count in volume and muscle sets
// but never as strength (PRs, e1RM, Ghost targets).
enum SetKind { working, warmUp, drop }

// LOG-04 AC1: what a set not logged yet will be logged as.
@freezed
abstract class SetMark with _$SetMark {
  const factory SetMark({
    @Default(SetKind.working) SetKind kind,
    @Default(false) bool toFailure,
  }) = _SetMark;
}

// One exercise row of a workout, copied from the template at start so later
// template or library changes don't touch it (WKT-02 edge).
@freezed
abstract class SessionExercise with _$SessionExercise {
  const factory SessionExercise({
    required String id,
    required String exerciseId,
    required String name,
    @Default(3) int plannedSets,
    @Default(TargetKind.reps) TargetKind kind,
    @Default(8) int repMin,
    @Default(12) int repMax,
    @Default(45) int seconds,
    double? targetKg,
    // "Body only" equipment: 0 kg reads Bodyweight (edge).
    @Default(false) bool bodyweight,
    // LOG-03: rest after its sets, and the superset group it belongs to.
    @Default(120) int restSec,
    String? superset,
    // LOG-04 AC6: this workout's note on the exercise.
    String? note,
    // LOG-04 AC1: by set number, for sets not logged yet.
    @Default(<int, SetMark>{}) Map<int, SetMark> marks,
  }) = _SessionExercise;
}

@freezed
abstract class LoggedSet with _$LoggedSet {
  const factory LoggedSet({
    required String id,
    // The SessionExercise row it belongs to.
    required String rowId,
    required String exerciseId,
    // 1-based within its row.
    required int setNo,
    required double kg,
    int? reps,
    int? seconds,
    // LOG-02: stored at Finish; worked out on screen while in progress.
    @Default(false) bool isPr,
    @Default(SetKind.working) SetKind kind,
    @Default(false) bool toFailure,
  }) = _LoggedSet;
}

@freezed
abstract class WorkoutSession with _$WorkoutSession {
  const WorkoutSession._();

  const factory WorkoutSession({
    required String id,
    required String name,
    required List<SessionExercise> exercises,
    required DateTime date,
    required DateTime startedAt,
    @Default(<LoggedSet>[]) List<LoggedSet> sets,
    String? templateId,
    // The cycle day it was started for; Finish marks it done (AC9).
    String? cycleId,
    String? dayId,
    int? dayIndex,
    DateTime? endedAt,
    // LOG-07: when the latest set was logged, for a workout left open.
    DateTime? lastSetAt,
    // LOG-03: the rest in progress, if any (rules in rest_timer.dart).
    Rest? rest,
    // LOG-05: added on the summary after Finish.
    String? note,
    // LOG-06: 1–5, or null.
    int? effort,
  }) = _WorkoutSession;

  List<LoggedSet> setsOf(String rowId) => [
    for (final s in sets)
      if (s.rowId == rowId) s,
  ]..sort((a, b) => a.setNo.compareTo(b.setNo));
}

// LOG-03. A running rest has [endsAt]; a paused one has [pausedLeftMs]. Time
// left is always worked out from the clock, so leaving the app changes
// nothing (AC6).
@freezed
abstract class Rest with _$Rest {
  const factory Rest({
    DateTime? endsAt,
    int? pausedLeftMs,
    String? nextRowId,
    int? nextSetNo,
  }) = _Rest;
}
