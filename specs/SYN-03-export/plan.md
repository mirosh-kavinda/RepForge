# SYN-03: plan

Spec: ./spec.md (must be Approved)
Status: Approved

## Approach

A new `export` feature. The data layer reads every live record from Drift into plain maps
(`ExportData`). Pure-Dart domain code turns that into named files: one CSV per kind and
`repforge.json`. A worker isolate builds the files and zips them, and the zip is written to a
temporary `exports/` folder. The Export screen shows progress and then opens the share sheet.
The temporary file is deleted when the share sheet closes or the export fails.

## Files

| Path | New / changed | Purpose |
|---|---|---|
| `pubspec.yaml` | changed | `archive` from transitive to direct |
| `lib/features/export/domain/csv.dart` | new | CSV quoting, cell formats (ISO dates, dot decimals) (AC6) |
| `lib/features/export/domain/export_data.dart` | new | `ExportData` records per kind, units, exercise names |
| `lib/features/export/domain/export_files.dart` | new | `exportFiles(data, exportedAt)` → file name → text (AC2–AC5, AC8) |
| `lib/features/export/domain/data_exporter.dart` | new | `DataExporter`, `ExportCancel`, `ExportFile`, `ExportShare` ports |
| `lib/features/export/data/drift_export_reader.dart` | new | live rows only, finished workouts only (AC7) |
| `lib/features/export/data/drift_data_exporter.dart` | new | read → isolate build + zip → temp file; cancel, cleanup (AC1, AC10, AC11) |
| `lib/features/export/data/share_plus_export_share.dart` | new | share sheet, shared / dismissed (AC1, AC11) |
| `lib/features/export/data/providers.dart` | new | `dataExporter`, `exportShare` |
| `lib/features/export/presentation/export_screen.dart` | new | progress, share, result messages (AC1, AC10, AC11) |
| `lib/features/settings/presentation/profile_screen.dart` | changed | "Export my data" row (AC1) |
| `lib/app/router.dart` | changed | `/profile/export` |
| `lib/app/l10n/app_en.arb` | changed | strings |
| `docs/architecture.md` | changed | export note, `archive` package |

## Data

Read only. No schema change. Units come from the profile row; with no profile they are metric.

Exported, live rows only (`deleted_at` null):
- workouts with `ended_at` set, and their sets;
- body snapshots, goals, goal check-ins, templates, cycles, schedule days, custom exercises;
- the profile.

Check-ins of a deleted goal and day records of a deleted cycle go with it: deleting a goal or
cycle doesn't cascade in the database.

Exercise names come from the session's own row copy for sets. Other names come from the
catalog, then from custom exercises, deleted ones included (edge).

Never exported: progress photos, notification log, app_meta (theme, quiet hours), outbox,
`syncState`, `rest`.

Files and columns (with `units = imperial`, each kg column is followed by a `lb` column and
each cm column by an `in` column, to one decimal):
- `workouts.csv`: id, date, name, started_at, ended_at, duration_min, note
- `sets.csv`: workout_id, workout_date, workout_name, exercise_id, exercise_name, set_number,
  kg, reps, seconds, set_type, to_failure, pr, exercise_note, logged_at
- `body_snapshots.csv`: id, date, weight_kg, waist_cm, neck_cm, hip_cm, body_fat_pct, activity
- `goals.csv`: id, type, exercise_id, exercise_name, start_kg, target_kg, deadline, pinned,
  created_at, achieved_at
- `goal_check_ins.csv`: id, goal_id, week, value_kg, projected_on, reason, pace
- `workout_templates.csv`: one row per template exercise: template_id, template_name,
  position, exercise_id, exercise_name, sets, target, rep_min, rep_max, seconds, target_kg,
  rest_sec, superset
- `cycles.csv`: one row per cycle day: cycle_id, cycle_name, mode, active, start_date,
  day_number, workout_id, workout_name
- `cycle_days.csv`: id, cycle_id, cycle_name, date, day_number, status, workout_id, linked_date
- `custom_exercises.csv`: id, name, equipment, primary_muscles, secondary_muscles, notes
- `profile.csv`: goal, level, units, sex, birth_year, height_cm, activity_level,
  default_rest_sec
- `repforge.json`: `{format: "repforge-export", version: 1, exportedAt, units, profile,
  workouts[{…, sets[]}], bodySnapshots, goals, goalCheckIns, workoutTemplates, cycles,
  cycleDays, customExercises}`. Every record keeps `id` and `updatedAt`. Values stay as
  stored (metric). JSON text columns are nested JSON.

## Key decisions

- Read through Drift tables directly, not the feature repositories. One place lists every
  kind, so a new table has to be added deliberately. (AC2, AC7)
- CSV formatting:
  - a UTF-8 BOM and CRLF rows, so Excel and Numbers open the file as UTF-8;
  - RFC 4180 quoting;
  - calendar dates as `YYYY-MM-DD`, instants as UTC with `Z`;
  - decimals with a dot whatever the phone's locale;
  - kg trimmed to 3 decimals, lb / in to 1. (AC4, AC6)
- Cells that start with `=`, `+`, `-` or `@` are text, prefixed with `'` (CSV injection). A
  negative number is still a number. (AC6)
- Building and zipping run in `Isolate.run`, so the UI stays responsive. The runner is
  injectable so tests can run it inline. (AC10)
- Cancel is a flag checked between tables and before the write. Cancelling or failing
  deletes the partial file. Leaving the screen cancels. (AC10, edge low storage)
- One fixed path per day, `exports/repforge-export-YYYY-MM-DD.zip`. Each export overwrites
  it and clears older files in `exports/`. (AC1, edge two exports)
- The share result decides the message:
  - `success` or `unavailable` counts as shared;
  - `dismissed` shows "Export not shared";
  - the file is deleted either way. (AC11)
- No network and no auth checks at all. Guests export the same way. (AC9)
- No analytics event. (NFR-04)

## Packages

- archive: pure Dart zip. It is already in the lock file as a transitive dependency, now made
  direct.

## Error handling

- Any exception while reading, building or writing gives "Couldn't make the export",
  deletes the partial file and offers Try again.
- If sharing throws, the screen shows "Export not shared" and the file is deleted.

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| AC6, edges | `test/features/export/domain/csv_test.dart` | unit |
| AC2–AC5, AC8 | `test/features/export/domain/export_files_test.dart` | unit |
| AC7, edge deleted custom exercise | `test/features/export/data/drift_export_reader_test.dart` | unit (in-memory Drift) |
| AC1, AC10, AC11, edges | `test/features/export/data/drift_data_exporter_test.dart` | unit (temp dir, zip read back, 2-year timing) |
| AC1, AC9–AC11, NFR-06 | `test/features/export/presentation/export_screen_test.dart` | widget |
| AC1 | `test/features/settings/presentation/profile_screen_test.dart` | widget |

## Risks

- On Android the share sheet can return `unavailable`. We then can't tell shared from
  dismissed, so the screen says "shared".
- The file is deleted as soon as the share sheet closes. A target app that copies lazily
  could miss it. share_plus hands the file over with a content URI before the sheet closes,
  so this is accepted.
