import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/metrics/units.dart';
import '../../../data/local/app_database.dart';
import '../../../data/local/base_columns.dart';
import '../domain/data_exporter.dart';
import '../domain/export_data.dart';

// Values as Dart holds them: dates stay DateTime for the domain to format.
class _Raw implements ValueSerializer {
  const _Raw();

  @override
  T fromJson<T>(dynamic json) => json as T;

  @override
  dynamic toJson<T>(T value) => value;
}

// Stored as JSON text; exported as nested values.
const _jsonKeys = {
  'exercises',
  'days',
  'results',
  'primaryMuscles',
  'secondaryMuscles',
  'platesMetric',
  'platesImperial',
};

// Phone-only state, never exported.
const _skip = {'syncState', 'rest'};

Rec _rec(DataClass row) => {
  for (final MapEntry(:key, :value)
      in row.toJson(serializer: const _Raw()).entries)
    if (!_skip.contains(key))
      key: _jsonKeys.contains(key) && value is String ? _decode(value) : value,
};

Object? _decode(String s) {
  try {
    return jsonDecode(s);
  } on FormatException {
    return s;
  }
}

// SYN-03: every live record (AC7: no deleted ones, no workout in progress).
class DriftExportReader {
  DriftExportReader(this._db);

  final AppDatabase _db;

  static const steps = 10;

  Future<ExportData> read({
    void Function(int done)? onStep,
    ExportCancel? cancel,
  }) async {
    var done = 0;
    Future<T> step<T>(Future<T> Function() f) async {
      cancel?.check();
      final r = await f();
      onStep?.call(++done);
      return r;
    }

    final db = _db;
    final profile = await step(() => db.selectActive(db.userProfiles).get());
    final sessions = await step(
      () =>
          (db.selectActive(db.workoutSessions)
                ..where((s) => s.endedAt.isNotNull())
                ..orderBy([
                  (s) => OrderingTerm.asc(s.date),
                  (s) => OrderingTerm.asc(s.startedAt),
                ]))
              .get(),
    );
    final sets = await step(
      () =>
          (db.select(db.sessionSets)..orderBy([
                (s) => OrderingTerm.asc(s.loggedAt),
                (s) => OrderingTerm.asc(s.id),
              ]))
              .get(),
    );
    final body = await step(
      () => (db.selectActive(
        db.bodySnapshots,
      )..orderBy([(b) => OrderingTerm.asc(b.date)])).get(),
    );
    final goals = await step(
      () => (db.selectActive(
        db.goals,
      )..orderBy([(g) => OrderingTerm.asc(g.createdAt)])).get(),
    );
    final checkIns = await step(
      () =>
          (db.selectActive(db.goalCheckIns)..orderBy([
                (c) => OrderingTerm.asc(c.goalId),
                (c) => OrderingTerm.asc(c.week),
              ]))
              .get(),
    );
    final templates = await step(() => db.select(db.workoutTemplates).get());
    final cycles = await step(() => db.selectActive(db.cycles).get());
    final days = await step(
      () =>
          (db.selectActive(db.scheduleDays)..orderBy([
                (d) => OrderingTerm.asc(d.date),
                (d) => OrderingTerm.asc(d.cycleId),
              ]))
              .get(),
    );
    final (catalog, custom) = await step(
      () async => (
        await (db.selectOnly(db.catalogExercises)
              ..addColumns([db.catalogExercises.id, db.catalogExercises.name]))
            .get(),
        await db.select(db.customExercises).get(),
      ),
    );

    final setsBySession = <String, List<Rec>>{};
    for (final s in sets) {
      (setsBySession[s.sessionId] ??= []).add(_rec(s));
    }
    final p = profile.firstOrNull;
    // AC7: deleting a goal or cycle doesn't touch its check-ins or day
    // records; they go with it.
    final goalIds = {for (final g in goals) g.id};
    final cycleIds = {for (final c in cycles) c.id};

    return ExportData(
      units: p?.units == UnitSystem.imperial.name
          ? UnitSystem.imperial
          : UnitSystem.metric,
      profile: p == null ? null : _rec(p),
      workouts: [
        for (final w in sessions)
          {..._rec(w), 'sets': setsBySession[w.id] ?? const <Rec>[]},
      ],
      bodySnapshots: [for (final b in body) _rec(b)],
      goals: [for (final g in goals) _rec(g)],
      goalCheckIns: [
        for (final c in checkIns)
          if (goalIds.contains(c.goalId)) _rec(c),
      ],
      workoutTemplates: [
        for (final t in templates)
          if (t.deletedAt == null) _rec(t),
      ],
      cycles: [for (final c in cycles) _rec(c)],
      cycleDays: [
        for (final d in days)
          if (cycleIds.contains(d.cycleId)) _rec(d),
      ],
      customExercises: [
        for (final e in custom)
          if (e.deletedAt == null) _rec(e),
      ],
      // Deleted ones still name the sets and goals that used them (edge).
      exerciseNames: {
        for (final r in catalog)
          r.read(db.catalogExercises.id)!: r.read(db.catalogExercises.name)!,
        for (final e in custom) e.id: e.name,
      },
      templateNames: {for (final t in templates) t.id: t.name},
    );
  }
}
