import 'dart:convert';

import '../../../core/metrics/units.dart';
import 'csv.dart';
import 'export_data.dart';

const exportFormat = 'repforge-export';
const exportVersion = 1;

String exportFileName(DateTime localNow) =>
    'repforge-export-${cell(Day(localNow))}.zip';

// Stored as UTC midnight of a calendar day.
const _dayKeys = {
  'date',
  'week',
  'deadline',
  'startDate',
  'linkedDate',
  'projectedOn',
};

// AC2: file name → contents.
Map<String, String> exportFiles(ExportData d, {required DateTime exportedAt}) {
  final imp = d.units == UnitSystem.imperial;
  return {
    'workouts.csv': _workouts(d),
    'sets.csv': _sets(d, imp),
    'body_snapshots.csv': _body(d, imp),
    'goals.csv': _goals(d, imp),
    'goal_check_ins.csv': _checkIns(d, imp),
    'workout_templates.csv': _templates(d, imp),
    'cycles.csv': _cycles(d),
    'cycle_days.csv': _cycleDays(d),
    'custom_exercises.csv': _custom(d),
    'profile.csv': _profile(d, imp),
    'repforge.json': _json(d, exportedAt),
  };
}

T? _as<T>(Object? v) => v is T ? v : null;

DateTime? _at(Rec r, String k) => _as<DateTime>(r[k]);

Day? _day(Rec r, String k) => day(_at(r, k));

double? _num(Rec r, String k) => _as<num>(r[k])?.toDouble();

List<Rec> _list(Object? v) => [
  if (v is List)
    for (final x in v)
      if (x is Map) Map<String, Object?>.from(x),
];

// AC4: each metric column, then its imperial copy when the user uses lb.
List<String> _cols(List<String> names, bool imp) => [
  for (final n in names) ...[
    n,
    if (imp && n.endsWith('_kg')) n.replaceFirst(RegExp(r'kg$'), 'lb'),
    if (imp && n.endsWith('_cm')) n.replaceFirst(RegExp(r'cm$'), 'in'),
    if (imp && n == 'kg') 'lb',
  ],
];

List<Object?> _kg(double? kg, bool imp) => [
  kg,
  if (imp) oneDecimal(kg == null ? null : kgToLb(kg)),
];

List<Object?> _cm(double? cm, bool imp) => [
  cm,
  if (imp) oneDecimal(cm == null ? null : cmToIn(cm)),
];

String _workouts(ExportData d) => toCsv(
  [
    'id',
    'date',
    'name',
    'started_at',
    'ended_at',
    'duration_min',
    'note',
    'effort',
  ],
  [
    for (final w in d.workouts)
      [
        w['id'],
        _day(w, 'date'),
        w['name'],
        _at(w, 'startedAt'),
        _at(w, 'endedAt'),
        switch ((_at(w, 'startedAt'), _at(w, 'endedAt'))) {
          (final s?, final e?) => e.difference(s).inMinutes,
          _ => null,
        },
        w['note'],
        w['effort'],
      ],
  ],
);

String _kind(Object? k) => switch (k) {
  'warmUp' => 'warm-up',
  'drop' => 'drop',
  _ => 'working',
};

// AC3.
String _sets(ExportData d, bool imp) {
  final rows = <List<Object?>>[];
  for (final w in d.workouts) {
    final exercises = _list(w['exercises']);
    final order = {for (final (i, e) in exercises.indexed) e['id']: i};
    final byRow = {for (final e in exercises) e['id']: e};
    final sets = _list(w['sets'])
      ..sort((a, b) {
        final c = (order[a['rowId']] ?? 1 << 30).compareTo(
          order[b['rowId']] ?? 1 << 30,
        );
        return c != 0
            ? c
            : (_as<int>(a['setNo']) ?? 0).compareTo(_as<int>(b['setNo']) ?? 0);
      });
    for (final s in sets) {
      final row = byRow[s['rowId']];
      rows.add([
        w['id'],
        _day(w, 'date'),
        w['name'],
        s['exerciseId'],
        row?['name'] ?? d.exerciseNames[s['exerciseId']],
        s['setNo'],
        ..._kg(_num(s, 'kg'), imp),
        s['reps'],
        s['seconds'],
        _kind(s['kind']),
        s['toFailure'] == true,
        s['isPr'] == true,
        row?['note'],
        _at(s, 'loggedAt'),
      ]);
    }
  }
  return toCsv(
    _cols([
      'workout_id',
      'workout_date',
      'workout_name',
      'exercise_id',
      'exercise_name',
      'set_number',
      'kg',
      'reps',
      'seconds',
      'set_type',
      'to_failure',
      'pr',
      'exercise_note',
      'logged_at',
    ], imp),
    rows,
  );
}

String _body(ExportData d, bool imp) => toCsv(
  _cols([
    'id',
    'date',
    'weight_kg',
    'waist_cm',
    'neck_cm',
    'hip_cm',
    'body_fat_pct',
    'activity',
  ], imp),
  [
    for (final b in d.bodySnapshots)
      [
        b['id'],
        _day(b, 'date'),
        ..._kg(_num(b, 'weightKg'), imp),
        ..._cm(_num(b, 'waistCm'), imp),
        ..._cm(_num(b, 'neckCm'), imp),
        ..._cm(_num(b, 'hipCm'), imp),
        b['scaleBodyFatPct'],
        b['activity'],
      ],
  ],
);

// GOL-03 AC6: body-fat and habit goals aren't in kg.
bool _isMass(Map<String, Object?>? goal) =>
    goal?['type'] != 'bodyFat' && goal?['type'] != 'habit';

String _goals(ExportData d, bool imp) => toCsv(
  _cols([
    'id',
    'type',
    'exercise_id',
    'exercise_name',
    'start_kg',
    'target_kg',
    'deadline',
    'pinned',
    'created_at',
    'achieved_at',
    'start_value',
    'target_value',
  ], imp),
  [
    for (final g in d.goals)
      [
        g['id'],
        g['type'],
        g['exerciseId'],
        d.exerciseNames[g['exerciseId']],
        ..._kg(_isMass(g) ? _num(g, 'startValue') : null, imp),
        ..._kg(_isMass(g) ? _num(g, 'targetValue') : null, imp),
        _day(g, 'deadline'),
        g['pinned'] == true,
        _at(g, 'createdAt'),
        _at(g, 'achievedAt'),
        if (_isMass(g)) ...[
          null,
          null,
        ] else ...[
          _num(g, 'startValue'),
          _num(g, 'targetValue'),
        ],
      ],
  ],
);

String _checkIns(ExportData d, bool imp) {
  final goals = {for (final g in d.goals) g['id']: g};
  return toCsv(
    _cols([
      'id',
      'goal_id',
      'week',
      'value_kg',
      'projected_on',
      'reason',
      'pace',
      'value',
    ], imp),
    [
      for (final c in d.goalCheckIns)
        [
          c['id'],
          c['goalId'],
          _day(c, 'week'),
          ..._kg(_isMass(goals[c['goalId']]) ? _num(c, 'value') : null, imp),
          _day(c, 'projectedOn'),
          c['reason'],
          c['pace'],
          if (_isMass(goals[c['goalId']])) null else _num(c, 'value'),
        ],
    ],
  );
}

String _templates(ExportData d, bool imp) => toCsv(
  _cols([
    'template_id',
    'template_name',
    'position',
    'exercise_id',
    'exercise_name',
    'sets',
    'target',
    'rep_min',
    'rep_max',
    'seconds',
    'target_kg',
    'rest_sec',
    'superset',
  ], imp),
  [
    for (final t in d.workoutTemplates)
      for (final (i, e) in _list(t['exercises']).indexed)
        [
          t['id'],
          t['name'],
          i + 1,
          e['exerciseId'],
          d.exerciseNames[e['exerciseId']],
          e['sets'] ?? 3,
          e['kind'] ?? 'reps',
          e['repMin'],
          e['repMax'],
          e['seconds'],
          ..._kg(_num(e, 'targetKg'), imp),
          e['restSec'],
          e['superset'],
        ],
  ],
);

String _cycles(ExportData d) => toCsv(
  [
    'cycle_id',
    'cycle_name',
    'mode',
    'active',
    'start_date',
    'day_number',
    'workout_id',
    'workout_name',
  ],
  [
    for (final c in d.cycles)
      // A cycle with no days still gets its row.
      for (final (i, day)
          in (_list(c['days']).isEmpty
                  ? [<String, Object?>{}]
                  : _list(c['days']))
              .indexed)
        [
          c['id'],
          c['name'],
          c['mode'],
          c['isActive'] == true,
          _day(c, 'startDate'),
          if (day.isEmpty) null else i + 1,
          day['workoutId'],
          d.templateNames[day['workoutId']],
        ],
  ],
);

String _cycleDays(ExportData d) {
  final cycles = {for (final c in d.cycles) c['id']: c};
  return toCsv(
    [
      'id',
      'cycle_id',
      'cycle_name',
      'date',
      'day_number',
      'status',
      'workout_id',
      'linked_date',
    ],
    [
      for (final r in d.cycleDays)
        [
          r['id'],
          r['cycleId'],
          cycles[r['cycleId']]?['name'],
          _day(r, 'date'),
          switch (_as<int>(r['dayIndex'])) {
            final i? => i + 1,
            null => null,
          },
          r['status'],
          r['workoutId'] ??
              _list(
                cycles[r['cycleId']]?['days'],
              ).where((x) => x['id'] == r['dayId']).firstOrNull?['workoutId'],
          _day(r, 'linkedDate'),
        ],
    ],
  );
}

String _custom(ExportData d) => toCsv(
  ['id', 'name', 'equipment', 'primary_muscles', 'secondary_muscles', 'notes'],
  [
    for (final e in d.customExercises)
      [
        e['id'],
        e['name'],
        e['equipment'],
        _as<List<Object?>>(e['primaryMuscles'])?.join('; '),
        _as<List<Object?>>(e['secondaryMuscles'])?.join('; '),
        e['notes'],
      ],
  ],
);

String _profile(ExportData d, bool imp) => toCsv(
  _cols([
    'goal',
    'level',
    'units',
    'sex',
    'birth_year',
    'height_cm',
    'activity_level',
    'default_rest_sec',
  ], imp),
  [
    if (d.profile case final p?)
      [
        p['goal'],
        p['level'],
        p['units'],
        p['sex'],
        p['birthYear'],
        ..._cm(_num(p, 'heightCm'), imp),
        p['activityLevel'],
        p['defaultRestSec'],
      ],
  ],
);

Object? _plain(Object? v, [String? key]) => switch (v) {
  DateTime() when _dayKeys.contains(key) => cell(Day(v)),
  DateTime() => v.toUtc().toIso8601String(),
  Map() => {
    for (final MapEntry(:key, :value) in v.entries)
      '$key': _plain(value, '$key'),
  },
  List() => [for (final x in v) _plain(x)],
  _ => v,
};

// AC5: every record with its id and updatedAt, values as stored (metric).
String _json(ExportData d, DateTime exportedAt) =>
    const JsonEncoder.withIndent('  ').convert({
      'format': exportFormat,
      'version': exportVersion,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'units': d.units.name,
      'profile': _plain(d.profile),
      'workouts': _plain(d.workouts),
      'bodySnapshots': _plain(d.bodySnapshots),
      'goals': _plain(d.goals),
      'goalCheckIns': _plain(d.goalCheckIns),
      'workoutTemplates': _plain(d.workoutTemplates),
      'cycles': _plain(d.cycles),
      'cycleDays': _plain(d.cycleDays),
      'customExercises': _plain(d.customExercises),
      // Names for every exerciseId above, deleted custom ones included.
      'exerciseNames': d.exerciseNames,
    });
