import 'dart:async';

import 'package:repforge/features/logger/domain/session_repository.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/schedule/domain/day_record_repository.dart';

// Mirrors DriftSessionRepository's rules (WKT-02, LOG-01).
class FakeSessionRepository implements SessionRepository {
  FakeSessionRepository({
    this.days,
    WorkoutSession? active,
    Map<String, Map<int, LoggedSet>> last = const {},
  }) : _active = active,
       _last = {...last};

  final DayRecordRepository? days;
  WorkoutSession? _active;
  final Map<String, Map<int, LoggedSet>> _last;
  final finishedList = <WorkoutSession>[];
  // When Finish ends the workout.
  DateTime endAt = DateTime.utc(2026);
  Object? noteFails;
  final notes = <String, String?>{};
  Object? failWith;
  final _changes = StreamController<void>.broadcast();

  WorkoutSession? get active => _active;

  // Tells watchers that finished workouts changed (tests add to finishedList).
  void notify() => _changes.add(null);

  void _set(WorkoutSession? s) {
    _active = s;
    _changes.add(null);
  }

  void _fail() {
    if (failWith case final e?) throw e;
  }

  @override
  Stream<WorkoutSession?> watchActive() async* {
    yield _active;
    await for (final _ in _changes.stream) {
      yield _active;
    }
  }

  @override
  Future<String> start(WorkoutSession draft) async {
    _fail();
    if (_active case final a?) return a.id;
    _set(draft);
    return draft.id;
  }

  @override
  Future<void> logSet(String sessionId, LoggedSet set) async {
    _fail();
    _set(_active!.copyWith(sets: [..._active!.sets, set]));
  }

  @override
  Future<void> updateSet(
    String id, {
    required double kg,
    int? reps,
    int? seconds,
  }) async {
    _fail();
    _set(
      _active!.copyWith(
        sets: [
          for (final s in _active!.sets)
            s.id == id ? s.copyWith(kg: kg, reps: reps, seconds: seconds) : s,
        ],
      ),
    );
  }

  @override
  Future<void> markSet(
    String id, {
    required SetKind kind,
    required bool toFailure,
  }) async {
    _fail();
    _set(
      _active!.copyWith(
        sets: [
          for (final s in _active!.sets)
            s.id == id ? s.copyWith(kind: kind, toFailure: toFailure) : s,
        ],
      ),
    );
  }

  @override
  Future<Map<String, String>> lastNotes(
    Iterable<String> exerciseIds,
    DateTime before,
  ) async {
    final out = <String, String>{};
    final done = [
      for (final w in finishedList)
        if (w.endedAt!.isBefore(before)) w,
    ]..sort((a, b) => b.endedAt!.compareTo(a.endedAt!));
    for (final id in exerciseIds) {
      final w = done.where((w) => w.sets.any((x) => x.exerciseId == id));
      final note = w.firstOrNull?.exercises
          .where((r) => r.exerciseId == id && r.note != null)
          .firstOrNull
          ?.note;
      if (note != null) out[id] = note;
    }
    return out;
  }

  @override
  Future<void> deleteSet(String id) async {
    _fail();
    _set(
      _active!.copyWith(
        sets: [
          for (final s in _active!.sets)
            if (s.id != id) s,
        ],
      ),
    );
  }

  @override
  Future<void> setExercises(
    String sessionId,
    List<SessionExercise> rows,
  ) async {
    _fail();
    _set(_active!.copyWith(exercises: rows));
  }

  @override
  Future<Map<int, LoggedSet>> lastSets(String exerciseId) async =>
      _last[exerciseId] ?? const {};

  final Map<String, List<LoggedSet>> historyOf = {};

  @override
  Future<List<LoggedSet>> history(String exerciseId) async =>
      historyOf[exerciseId] ?? const [];

  @override
  Future<void> setRest(String sessionId, Rest? rest) async {
    _fail();
    if (_active case final a? when a.id == sessionId) {
      _set(a.copyWith(rest: rest));
    }
  }

  @override
  Future<void> discard(String sessionId) async {
    _fail();
    _set(null);
  }

  @override
  Future<WorkoutSession?> finished(String id) async {
    for (final s in finishedList) {
      if (s.id == id) {
        return notes.containsKey(id) ? s.copyWith(note: notes[id]) : s;
      }
    }
    return null;
  }

  @override
  Future<WorkoutSession?> previousOf(WorkoutSession s) async {
    WorkoutSession? best;
    for (final w in finishedList) {
      if (w.id == s.id || w.templateId == null) continue;
      if (w.templateId != s.templateId) continue;
      if (!w.endedAt!.isBefore(s.startedAt)) continue;
      if (best == null || w.endedAt!.isAfter(best.endedAt!)) best = w;
    }
    return best;
  }

  @override
  Future<Map<String, List<LoggedSet>>> lastBefore(
    Iterable<String> exerciseIds,
    DateTime before,
  ) async {
    final out = <String, List<LoggedSet>>{};
    for (final id in exerciseIds) {
      WorkoutSession? best;
      for (final w in finishedList) {
        if (!w.endedAt!.isBefore(before)) continue;
        if (!w.sets.any((x) => x.exerciseId == id)) continue;
        if (best == null || w.endedAt!.isAfter(best.endedAt!)) best = w;
      }
      if (best != null) {
        out[id] = [
          for (final x in best.sets)
            if (x.exerciseId == id) x,
        ];
      }
    }
    return out;
  }

  @override
  Future<List<({String id, String name})>> finishedOn(DateTime date) async => [
    for (final w in finishedList)
      if (w.date == date) (id: w.id, name: w.name),
  ];

  List<WorkoutSession> get _byEnd =>
      [...finishedList]..sort((a, b) => b.endedAt!.compareTo(a.endedAt!));

  @override
  Future<List<String>> recentExerciseIds({int limit = 10}) async {
    final out = <String>[];
    for (final w in _byEnd) {
      for (final x in w.sets) {
        if (!out.contains(x.exerciseId)) out.add(x.exerciseId);
      }
    }
    return out.take(limit).toList();
  }

  @override
  Stream<List<String>> watchRecentExerciseIds({int limit = 10}) async* {
    yield await recentExerciseIds(limit: limit);
    await for (final _ in _changes.stream) {
      yield await recentExerciseIds(limit: limit);
    }
  }

  @override
  Stream<String> watchFinishedVersion() async* {
    yield '${finishedList.length}';
    await for (final _ in _changes.stream) {
      yield '${finishedList.length}';
    }
  }

  // Tests change what "last time" was, then notify().
  void setLast(String exerciseId, Map<int, LoggedSet> sets) =>
      _last[exerciseId] = sets;

  Object? logFails;

  @override
  Future<List<ExerciseLogEntry>> exerciseLog(
    String exerciseId, {
    int? limit = 5,
    DateTime? since,
  }) async {
    if (logFails case final e?) throw e;
    return [
      for (final w in _byEnd)
        if (w.sets.any((x) => x.exerciseId == exerciseId) &&
            (since == null || !w.date.isBefore(since)))
          (
            date: w.date,
            sets: [
              for (final x in w.sets)
                if (x.exerciseId == exerciseId) x,
            ],
          ),
    ].take(limit ?? 1 << 30).toList();
  }

  @override
  Future<Map<String, int>> exerciseSetCounts() async {
    final out = <String, int>{};
    for (final w in finishedList) {
      for (final x in w.sets) {
        out[x.exerciseId] = (out[x.exerciseId] ?? 0) + 1;
      }
    }
    return out;
  }

  @override
  Future<List<({DateTime date, LoggedSet set})>> finishedSetsSince(
    DateTime? from, {
    DateTime? before,
  }) async => [
    for (final w in finishedList)
      if ((from == null || !w.date.isBefore(from)) &&
          (before == null || w.date.isBefore(before)))
        for (final x in w.sets) (date: w.date, set: x),
  ];

  @override
  Future<DateTime?> firstWorkoutDate() async => finishedList.isEmpty
      ? null
      : finishedList.map((w) => w.date).reduce((a, b) => a.isBefore(b) ? a : b);

  @override
  Future<List<DateTime>> finishedSince(DateTime since) async => [
    for (final w in finishedList)
      if (!w.endedAt!.isBefore(since)) w.endedAt!,
  ];

  @override
  Future<void> setReview(String id, {String? note, int? effort}) async {
    if (noteFails case final e?) throw e;
    final t = note?.trim();
    notes[id] = t == null || t.isEmpty ? null : t;
  }

  @override
  Future<void> finish(String sessionId, {DateTime? endedAt}) async {
    _fail();
    final s = _active!;
    if (s.sets.isEmpty) throw NoSetsLogged();
    if ((s.cycleId, s.dayId, s.dayIndex) case (final c?, final d?, final i?)) {
      await days?.markDone(
        cycleId: c,
        date: s.date,
        dayId: d,
        dayIndex: i,
        fromWorkout: true,
      );
    }
    finishedList.add(s.copyWith(endedAt: endedAt ?? endAt));
    _set(null);
  }
}
