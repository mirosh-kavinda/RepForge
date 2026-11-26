import 'package:drift/drift.dart';

import '../../../core/metrics/projection.dart';
import '../../../data/local/app_database.dart';
import '../../../data/local/base_columns.dart';
import '../../../data/sync/sync_state.dart';
import '../../../data/sync/synced_writer.dart';
import '../domain/goal_check_in.dart';
import '../domain/goal_check_in_repository.dart';
import '../domain/goal_rules.dart';

class DriftGoalCheckInRepository implements GoalCheckInRepository {
  DriftGoalCheckInRepository(this._db, {DateTime Function()? now})
    : _writer = SyncedWriter(_db, now: now);

  static const _table = 'goal_check_ins';
  static const _entity = 'goalCheckIn';

  final AppDatabase _db;
  final SyncedWriter _writer;

  static GoalCheckIn _fromRow(GoalCheckInRow r) => GoalCheckIn(
    id: r.id,
    goalId: r.goalId,
    week: r.week,
    value: r.value,
    projection: switch ((r.projectedOn, r.reason)) {
      (final d?, _) => OnTrack(d),
      (_, 'notOnTrack') => const NotOnTrack(),
      _ => const NotEnoughData(),
    },
    pace: r.pace == null ? null : Pace.values.byName(r.pace!),
    createdAt: r.createdAt,
  );

  static String? _reason(Projection p) => switch (p) {
    OnTrack() => null,
    NotOnTrack() => 'notOnTrack',
    NotEnoughData() => 'notEnoughData',
  };

  // Newest week first. Two phones offline in one week can each record it:
  // the earliest made counts (AC1).
  static List<GoalCheckIn> _perWeek(Iterable<GoalCheckInRow> rows) {
    final byWeek = <DateTime, GoalCheckIn>{};
    for (final r in rows) {
      final c = _fromRow(r);
      final had = byWeek[c.week];
      if (had == null || c.createdAt.isBefore(had.createdAt)) {
        byWeek[c.week] = c;
      }
    }
    return byWeek.values.toList()..sort((a, b) => b.week.compareTo(a.week));
  }

  @override
  Stream<List<GoalCheckIn>> watchFor(String goalId) => (_db.selectActive(
    _db.goalCheckIns,
  )..where((c) => c.goalId.equals(goalId))).watch().map(_perWeek);

  @override
  Stream<Map<String, List<GoalCheckIn>>> watchAll() =>
      _db.selectActive(_db.goalCheckIns).watch().map((rows) {
        final byGoal = <String, List<GoalCheckInRow>>{};
        for (final r in rows) {
          (byGoal[r.goalId] ??= []).add(r);
        }
        return {for (final e in byGoal.entries) e.key: _perWeek(e.value)};
      });

  @override
  Future<void> record(List<GoalCheckIn> checkIns) => _db.transaction(() async {
    for (final c in checkIns) {
      // A run that overlapped another has nothing left to add (AC1).
      final had = await (_db.selectActive(
        _db.goalCheckIns,
      )..where((r) => r.goalId.equals(c.goalId) & r.week.equals(c.week))).get();
      if (had.isNotEmpty) continue;
      await _writer.run(
        table: _table,
        entity: _entity,
        id: c.id,
        op: OutboxOp.create,
        write: (now) => _db
            .into(_db.goalCheckIns)
            .insert(
              GoalCheckInsCompanion.insert(
                id: Value(c.id),
                goalId: c.goalId,
                week: c.week,
                value: Value(c.value),
                projectedOn: Value(c.projectedOn),
                reason: Value(_reason(c.projection)),
                pace: Value(c.pace?.name),
                createdAt: c.createdAt,
                updatedAt: now,
              ),
            ),
      );
    }
  });
}
