import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/metrics/strength.dart' as metrics;
import '../../../data/local/database_provider.dart';
import '../../schedule/data/providers.dart';
import '../domain/rest_alarm.dart';
import '../domain/session_repository.dart';
import '../domain/set_kinds.dart';
import '../domain/summary.dart';
import '../domain/summary_share.dart';
import '../domain/workout_session.dart';
import 'drift_session_repository.dart';
import 'local_rest_alarm.dart';
import 'share_plus_summary_share.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
SessionRepository sessionRepository(Ref ref) => DriftSessionRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(dayRecordRepositoryProvider),
);

// LOG-03: the phone's "rest over" alert.
@Riverpod(keepAlive: true)
RestAlarm restAlarm(Ref ref) => LocalRestAlarm();

// The workout in progress, if any (WKT-02 AC8).
@riverpod
Stream<WorkoutSession?> activeSession(Ref ref) =>
    ref.watch(sessionRepositoryProvider).watchActive();

// UI-01: Home keeps history providers alive, so they must refresh themselves.
@riverpod
Stream<String> finishedVersion(Ref ref) =>
    ref.watch(sessionRepositoryProvider).watchFinishedVersion();

void _refreshWithFinished(Ref ref) => ref.watch(finishedVersionProvider);

// LOG-02 AC6: every finished set of one exercise, for PRs.
@riverpod
Future<List<LoggedSet>> exerciseHistory(Ref ref, String exerciseId) =>
    ref.watch(sessionRepositoryProvider).history(exerciseId);

// LOG-01 AC2: last finished session's sets of one exercise.
@riverpod
Future<Map<int, LoggedSet>> lastSets(Ref ref, String exerciseId) {
  _refreshWithFinished(ref);
  return ref.watch(sessionRepositoryProvider).lastSets(exerciseId);
}

// LOG-04 AC7: the exercise's note from its last finished workout before
// [before], if that one has a note.
@riverpod
Future<String?> lastNote(Ref ref, String exerciseId, DateTime before) async =>
    (await ref.watch(sessionRepositoryProvider).lastNotes([
      exerciseId,
    ], before))[exerciseId];

// UI-01 AC6: PR sets in workouts dated on or after [from].
@riverpod
Future<int> prCount(Ref ref, DateTime from) async {
  _refreshWithFinished(ref);
  final sets = await ref
      .read(sessionRepositoryProvider)
      .finishedSetsSince(from);
  return sets.where((s) => s.set.isPr).length;
}

// LOG-05 AC7.
@Riverpod(keepAlive: true)
SummaryShare summaryShare(Ref ref) => SharePlusSummaryShare();

// LOG-05 AC2–AC5: a finished workout's summary; null when it is gone.
@riverpod
Future<WorkoutSummary?> workoutSummary(Ref ref, String sessionId) async {
  final repo = ref.watch(sessionRepositoryProvider);
  final s = await repo.finished(sessionId);
  if (s == null) return null;
  final previous = await repo.previousOf(s);
  final last = await repo.lastBefore([
    for (final x in s.sets) x.exerciseId,
  ], s.startedAt);
  return buildSummary(s, previous: previous, lastByExercise: last);
}

// LOG-05 AC8: finished workouts on a calendar date.
@riverpod
Future<List<({String id, String name})>> finishedOn(Ref ref, DateTime date) =>
    ref.watch(sessionRepositoryProvider).finishedOn(date);

// EXL-01 AC1.
@riverpod
Stream<List<String>> recentExercises(Ref ref) =>
    ref.watch(sessionRepositoryProvider).watchRecentExerciseIds();

// EXL-02 AC7.
@riverpod
Future<List<ExerciseLogEntry>> exerciseLog(Ref ref, String exerciseId) =>
    ref.watch(sessionRepositoryProvider).exerciseLog(exerciseId);

// EXL-02 AC7: best estimated 1RM ever; null when none.
@riverpod
Future<double?> exerciseBestE1rm(Ref ref, String exerciseId) async {
  final sets = await ref.watch(exerciseHistoryProvider(exerciseId).future);
  return metrics.bestE1rm([for (final s in sets) ?forStrength(s)]);
}
