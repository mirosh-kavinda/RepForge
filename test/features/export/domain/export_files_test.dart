import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/core/metrics/units.dart';
import 'package:repforge/features/export/domain/export_data.dart';
import 'package:repforge/features/export/domain/export_files.dart';

List<String> lines(String csv) =>
    csv.replaceFirst('﻿', '').split('\r\n')..removeLast();

DateTime d(int day, [int h = 0]) => DateTime.utc(2026, 11, day, h);

final workout = <String, Object?>{
  'id': 'w1',
  'name': 'Push',
  'date': d(23),
  'startedAt': d(23, 9),
  'endedAt': d(23, 10),
  'note': 'Felt strong',
  'updatedAt': d(23, 10),
  'exercises': [
    {
      'id': 'r1',
      'exerciseId': 'bench',
      'name': 'Bench Press',
      'note': 'Elbows in',
    },
    {'id': 'r2', 'exerciseId': 'dips', 'name': 'Dips'},
  ],
  'sets': [
    {
      'id': 's3',
      'rowId': 'r2',
      'exerciseId': 'dips',
      'setNo': 1,
      'kg': 0.0,
      'reps': 12,
      'kind': 'working',
      'toFailure': true,
      'isPr': false,
      'loggedAt': d(23, 9),
    },
    {
      'id': 's2',
      'rowId': 'r1',
      'exerciseId': 'bench',
      'setNo': 2,
      'kg': 100.0,
      'reps': 5,
      'kind': 'working',
      'toFailure': false,
      'isPr': true,
      'loggedAt': d(23, 9),
    },
    {
      'id': 's1',
      'rowId': 'r1',
      'exerciseId': 'bench',
      'setNo': 1,
      'kg': 60.0,
      'reps': 8,
      'kind': 'warmUp',
      'toFailure': false,
      'isPr': false,
      'loggedAt': d(23, 9),
    },
  ],
};

ExportData data({UnitSystem units = UnitSystem.metric}) => ExportData(
  units: units,
  profile: {
    'id': 'me',
    'units': units.name,
    'heightCm': 180.0,
    'birthYear': 1990,
    'defaultRestSec': 120,
    'updatedAt': d(1),
  },
  workouts: [workout],
  bodySnapshots: [
    {
      'id': 'b1',
      'date': d(20),
      'weightKg': 80.0,
      'waistCm': 85.0,
      'updatedAt': d(20),
    },
  ],
  goals: [
    {
      'id': 'g1',
      'type': 'strength',
      'exerciseId': 'bench',
      'startValue': 100.0,
      'targetValue': 120.0,
      'deadline': d(30),
      'pinned': true,
      'createdAt': d(1),
      'updatedAt': d(1),
    },
  ],
  goalCheckIns: [
    {
      'id': 'c1',
      'goalId': 'g1',
      'week': d(16),
      'value': 110.0,
      'pace': 'onPace',
      'updatedAt': d(23),
    },
  ],
  workoutTemplates: [
    {
      'id': 't1',
      'name': 'Push',
      'updatedAt': d(1),
      'exercises': [
        {'id': 'x', 'exerciseId': 'bench', 'sets': 3, 'targetKg': 100.0},
      ],
    },
  ],
  cycles: [
    {
      'id': 'cy',
      'name': 'PPL',
      'mode': 'rolling',
      'isActive': true,
      'startDate': d(2),
      'updatedAt': d(2),
      'days': [
        {'id': 'day1', 'workoutId': 't1'},
        {'id': 'day2', 'workoutId': null},
      ],
    },
  ],
  cycleDays: [
    {
      'id': 'sd',
      'cycleId': 'cy',
      'date': d(23),
      'dayId': 'day1',
      'dayIndex': 0,
      'status': 'done',
      'updatedAt': d(23),
    },
  ],
  customExercises: [
    {
      'id': 'cx',
      'name': 'Landmine, "angled"',
      'equipment': 'barbell',
      'primaryMuscles': ['chest', 'shoulders'],
      'secondaryMuscles': <String>[],
      'updatedAt': d(1),
    },
  ],
  exerciseNames: {'bench': 'Bench Press', 'dips': 'Dips'},
  templateNames: {'t1': 'Push'},
);

void main() {
  group('SYN-03 export files', () {
    test('AC2 one CSV per kind plus repforge.json', () {
      expect(exportFiles(data(), exportedAt: d(27)).keys, {
        'workouts.csv',
        'sets.csv',
        'body_snapshots.csv',
        'goals.csv',
        'goal_check_ins.csv',
        'workout_templates.csv',
        'cycles.csv',
        'cycle_days.csv',
        'custom_exercises.csv',
        'profile.csv',
        'repforge.json',
      });
    });

    test('AC1 the zip name carries the date', () {
      expect(
        exportFileName(DateTime(2026, 11, 27, 23, 59)),
        'repforge-export-2026-11-27.zip',
      );
    });

    test('AC3 sets: in workout order, with type, failure, PR and notes', () {
      final f = exportFiles(data(), exportedAt: d(27));
      expect(lines(f['sets.csv']!), [
        'workout_id,workout_date,workout_name,exercise_id,exercise_name,'
            'set_number,kg,reps,seconds,set_type,to_failure,pr,exercise_note,'
            'logged_at',
        'w1,2026-11-23,Push,bench,Bench Press,1,60,8,,warm-up,false,false,'
            'Elbows in,2026-11-23T09:00:00.000Z',
        'w1,2026-11-23,Push,bench,Bench Press,2,100,5,,working,false,true,'
            'Elbows in,2026-11-23T09:00:00.000Z',
        'w1,2026-11-23,Push,dips,Dips,1,0,12,,working,true,false,,'
            '2026-11-23T09:00:00.000Z',
      ]);
      expect(lines(f['workouts.csv']!), [
        'id,date,name,started_at,ended_at,duration_min,note,effort',
        'w1,2026-11-23,Push,2026-11-23T09:00:00.000Z,'
            '2026-11-23T10:00:00.000Z,60,Felt strong,',
      ]);
    });

    test('AC4 metric: kg and cm only', () {
      final f = exportFiles(data(), exportedAt: d(27));
      expect(lines(f['body_snapshots.csv']!), [
        'id,date,weight_kg,waist_cm,neck_cm,hip_cm,body_fat_pct,activity',
        'b1,2026-11-20,80,85,,,,',
      ]);
    });

    test('AC4 imperial: kg and lb, cm and in, one decimal', () {
      final f = exportFiles(
        data(units: UnitSystem.imperial),
        exportedAt: d(27),
      );
      expect(lines(f['body_snapshots.csv']!), [
        'id,date,weight_kg,weight_lb,waist_cm,waist_in,neck_cm,neck_in,'
            'hip_cm,hip_in,body_fat_pct,activity',
        'b1,2026-11-20,80,176.4,85,33.5,,,,,,',
      ]);
      final sets = lines(f['sets.csv']!);
      expect(sets.first, contains(',kg,lb,reps,'));
      expect(sets[2], contains(',100,220.5,5,'));
      expect(
        lines(f['goals.csv']!).last,
        contains(',100,220.5,120,264.6,2026-11-30,'),
      );
      expect(lines(f['goal_check_ins.csv']!).last, contains(',110,242.5,'));
      expect(lines(f['profile.csv']!).last, contains(',180,70.9,'));
      expect(lines(f['workout_templates.csv']!).last, contains(',100,220.5,'));
    });

    test('AC2 templates, cycles and day records, one row per item', () {
      final f = exportFiles(data(), exportedAt: d(27));
      expect(
        lines(f['workout_templates.csv']!).last,
        startsWith('t1,Push,1,bench,Bench Press,3,reps,'),
      );
      expect(lines(f['cycles.csv']!).skip(1), [
        'cy,PPL,rolling,true,2026-11-02,1,t1,Push',
        'cy,PPL,rolling,true,2026-11-02,2,,',
      ]);
      expect(
        lines(f['cycle_days.csv']!).last,
        'sd,cy,PPL,2026-11-23,1,done,t1,',
      );
      expect(
        lines(f['custom_exercises.csv']!).last,
        'cx,"Landmine, ""angled""",barbell,chest; shoulders,,',
      );
      expect(
        lines(f['goals.csv']!).last,
        startsWith('g1,strength,bench,Bench Press,100,120,2026-11-30,true,'),
      );
    });

    test('AC5 JSON: format version, ids, updatedAt, values as stored', () {
      final j =
          jsonDecode(
                exportFiles(
                  data(units: UnitSystem.imperial),
                  exportedAt: d(27, 8),
                )['repforge.json']!,
              )
              as Map<String, dynamic>;
      expect(j['format'], 'repforge-export');
      expect(j['version'], 1);
      expect(j['exportedAt'], '2026-11-27T08:00:00.000Z');
      expect(j['units'], 'imperial');
      final w = (j['workouts'] as List).single as Map<String, dynamic>;
      expect(w['id'], 'w1');
      expect(w['date'], '2026-11-23');
      expect(w['updatedAt'], '2026-11-23T10:00:00.000Z');
      expect(w['sets'] as List, hasLength(3));
      expect(((w['sets'] as List)[1] as Map)['kg'], 100.0);
      expect(((j['bodySnapshots'] as List).single as Map)['weightKg'], 80.0);
      for (final k in [
        'bodySnapshots',
        'goals',
        'goalCheckIns',
        'workoutTemplates',
        'cycles',
        'cycleDays',
        'customExercises',
      ]) {
        final r = (j[k] as List).single as Map;
        expect(r['id'], isA<String>(), reason: k);
        expect(r['updatedAt'], isA<String>(), reason: k);
      }
      expect((j['profile'] as Map)['id'], 'me');
      expect(j['exerciseNames'], containsPair('bench', 'Bench Press'));
    });

    test('AC2 a cycle with no days still has its row', () {
      final f = exportFiles(
        const ExportData(
          cycles: [
            {'id': 'e', 'name': 'Empty', 'mode': 'rolling', 'days': <Object>[]},
          ],
        ),
        exportedAt: d(27),
      );
      expect(lines(f['cycles.csv']!).last, 'e,Empty,rolling,false,,,,');
    });

    test('AC8 no data: header-only CSVs and an empty JSON', () {
      final f = exportFiles(const ExportData(), exportedAt: d(27));
      for (final MapEntry(:key, :value) in f.entries) {
        if (key.endsWith('.csv')) {
          expect(lines(value), hasLength(1), reason: key);
        }
      }
      final j = jsonDecode(f['repforge.json']!) as Map<String, dynamic>;
      expect(j['workouts'], isEmpty);
      expect(j['profile'], isNull);
    });
  });
}
