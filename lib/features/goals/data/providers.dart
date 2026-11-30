import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/clock.dart';
import '../../../core/ids.dart';
import '../../../core/metrics/projection.dart';
import '../../../data/local/database_provider.dart';
import '../../../data/sync/providers.dart';
import '../../../data/sync/restore.dart';
import '../../body/data/providers.dart';
import '../../library/data/providers.dart';
import '../../logger/data/providers.dart';
import '../../progress/data/providers.dart';
import '../domain/check_in_rules.dart';
import '../domain/goal.dart';
import '../domain/goal_check_in.dart';
import '../domain/goal_check_in_repository.dart';
import '../domain/goal_repository.dart';
import '../domain/goal_rules.dart';
import 'drift_goal_check_in_repository.dart';
import 'drift_goal_repository.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
GoalRepository goalRepository(Ref ref) =>
    DriftGoalRepository(ref.watch(appDatabaseProvider));

// Newest first, achieved ones included.
@riverpod
Stream<List<Goal>> goals(Ref ref) =>
    ref.watch(goalRepositoryProvider).watchAll();

// AC3, AC4: a lift's per-workout best e1RM, body weight, or a GOL-03 type;
// oldest first. [since] only for habits; without it they have no history.
@riverpod
Future<List<Measurement>> goalHistory(
  Ref ref,
  GoalType type,
  String? exerciseId, {
  DateTime? since,
}) async {
  switch (type) {
    case GoalType.strength:
      // A finished workout changes it.
      ref.watch(activeSessionProvider);
      final log = await ref
          .read(sessionRepositoryProvider)
          .exerciseLog(exerciseId!, limit: null);
      return strengthHistory(log);
    case GoalType.bodyWeight:
      return weightHistory(await ref.watch(bodySnapshotsProvider.future));
    case GoalType.bodyFat:
      return bodyFatHistory(await ref.watch(bodySnapshotsProvider.future));
    case GoalType.habit:
      if (since == null) return const [];
      final today = ref.watch(todayProvider);
      // Also workouts a restore or another phone brings.
      ref.watch(finishedVersionProvider);
      final done = await ref
          .read(sessionRepositoryProvider)
          .finishedSince(since);
      return habitHistory(since, done, today);
  }
}

GoalHistoryProvider goalHistoryFor(Goal g) => goalHistoryProvider(
  g.type,
  g.exerciseId,
  since: g.type == GoalType.habit ? g.createdAt : null,
);

// AC4, AC5.
@riverpod
Future<GoalStatus> goalStatusOf(Ref ref, Goal goal) async => goalStatus(
  goal,
  await ref.watch(goalHistoryFor(goal).future),
  ref.watch(todayProvider),
);

// AC6: marks active goals achieved once their data reaches the target. Re-runs
// whenever goals or their data change; its own write leaves nothing to do.
@riverpod
Future<void> goalSettler(Ref ref) async {
  final all = await ref.watch(goalsProvider.future);
  final repo = ref.read(goalRepositoryProvider);
  for (final g in all.where((g) => g.isActive)) {
    final history = await ref.watch(goalHistoryFor(g).future);
    if (reachedOn(g, history) case final date?) {
      try {
        await repo.achieve(g.id, date);
      } on Object {
        // Retried on the next change.
      }
    }
  }
}

// AC10.
@riverpod
AsyncValue<Goal?> homeGoalOf(Ref ref) =>
    ref.watch(goalsProvider).whenData(homeGoal);

// AC2, edge: logged lifts that have an estimated 1RM, with the current one.
@riverpod
Future<List<({String id, String name, double current})>> goalLifts(
  Ref ref,
) async {
  final lifts = await ref.watch(loggedExercisesProvider.future);
  final histories = await Future.wait([
    for (final l in lifts)
      ref.watch(goalHistoryProvider(GoalType.strength, l.id).future),
  ]);
  return [
    for (final (i, l) in lifts.indexed)
      if (histories[i].lastOrNull case final m?)
        (id: l.id, name: l.name, current: m.value),
  ];
}

// Edge: a deleted custom exercise still has its name.
@riverpod
Future<String> goalLiftName(Ref ref, String id) async =>
    (await ref.watch(exerciseByIdProvider(id).future))?.name ??
    id.replaceAll('_', ' ');

@Riverpod(keepAlive: true)
GoalCheckInRepository goalCheckInRepository(Ref ref) =>
    DriftGoalCheckInRepository(ref.watch(appDatabaseProvider));

// GOL-02: every goal's check-ins, newest first.
@riverpod
Stream<Map<String, List<GoalCheckIn>>> goalCheckIns(Ref ref) =>
    ref.watch(goalCheckInRepositoryProvider).watchAll();

// GOL-02 AC2.
@riverpod
Stream<List<GoalCheckIn>> goalCheckInsOf(Ref ref, String goalId) =>
    ref.watch(goalCheckInRepositoryProvider).watchFor(goalId);

// GOL-02 AC4, AC5: why a goal is drifting, or null.
@riverpod
AsyncValue<Drift?> goalDriftOf(Ref ref, String goalId) => ref
    .watch(goalCheckInsProvider)
    .whenData((all) => driftOf(all[goalId] ?? const []));

// GOL-02 AC1, AC9: records last week's check-in for each active goal that
// has none, on any run of the app. Its own write leaves nothing to do.
@riverpod
Future<void> goalCheckInRecorder(Ref ref) async {
  // SYN-02: until a restore is decided and done, the history is partial and
  // a check-in, frozen once made, would be wrong.
  final restore = await ref.watch(restoreStateProvider.future);
  if (restore == RestoreState.offered || restore == RestoreState.restoring) {
    return;
  }
  final today = ref.watch(todayProvider);
  final all = await ref.watch(goalsProvider.future);
  final existing = await ref.watch(goalCheckInsProvider.future);
  final week = checkInWeek(today);
  final waiting = [
    for (final g in all)
      if (g.isActive &&
          !(existing[g.id] ?? const []).any((c) => c.week == week))
        g,
  ];
  if (waiting.isEmpty) return;
  final histories = <String, List<Measurement>>{};
  for (final g in waiting) {
    try {
      histories[g.id] = await ref.watch(goalHistoryFor(g).future);
    } on Object {
      // That goal waits for the next run.
    }
  }
  if (!ref.mounted) return;
  final due = dueCheckIns(
    goals: waiting,
    existing: existing,
    histories: histories,
    today: today,
    now: ref.read(clockProvider)(),
    newId: newId,
  );
  if (due.isEmpty) return;
  try {
    await ref.read(goalCheckInRepositoryProvider).record(due);
  } on Object {
    // Still missing, so retried on the next run.
  }
}

// GOL-02 AC6, AC9: active goals that became drifting at their latest
// check-in, with it. That check-in is last week's, or the week before's when
// an alert held by quiet hours runs past Sunday midnight; the planner drops
// those already shown.
@riverpod
Future<List<(Goal, GoalCheckIn)>> goalsNewlyDrifting(Ref ref) async {
  final last = checkInWeek(ref.watch(todayProvider));
  final before = DateTime.utc(last.year, last.month, last.day - 7);
  final all = await ref.watch(goalsProvider.future);
  final checkIns = await ref.watch(goalCheckInsProvider.future);
  return [
    for (final g in all)
      if (g.isActive)
        if (checkIns[g.id] case final c?
            when (c.first.week == last || c.first.week == before) &&
                becameDrifting(c))
          (g, c.first),
  ];
}
