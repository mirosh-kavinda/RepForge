# LOG-04: plan

Spec: ./spec.md (Approved)
Status: Approved

## Approach

Each logged set gains a kind (working / warm-up / drop) and a to-failure flag, stored as two
new `session_sets` columns. Every place that turns a set into a metric goes through two
helpers, `forVolume` and `forStrength`, which use the existing `warmup` flag on the metrics
set: warm-ups are left out of everything, and drop sets are left out of strength. A pending set's kind and
flag live on its workout row until it is logged. Exercise notes are a field on the workout's
row copy, which is already stored as JSON.

## Files

| Path | New / changed | Purpose |
|---|---|---|
| `lib/data/local/app_database.dart` | changed | `session_sets.kind` (text, default working), `to_failure` (bool, default false); schema 19 → 20 (AC9) |
| `lib/features/logger/domain/workout_session.dart` | changed | `SetKind`; `LoggedSet.kind`, `toFailure`; `SessionExercise.note`, `marks` (pending set n → kind, failure) |
| `lib/features/logger/domain/set_kinds.dart` | new | `forVolume`, `forStrength` (→ metrics set or null), `setLabel` (W1, W2 / 1, 2 …), `plannedMark(row, n, last)` (AC2–AC5) |
| `lib/features/logger/domain/ghost.dart` | changed | targets from working sets only; warm-up / drop prefill = last time's values; `prSets` working sets only (AC3–AC5) |
| `lib/features/logger/domain/logger_rules.dart` | changed | a set that isn't a warm-up never pre-fills from a warm-up; the row count adds last time's warm-ups and drops (AC5) |
| `lib/features/logger/domain/summary.dart` | changed | volume via `forVolume` (AC3, AC4) |
| `lib/features/logger/domain/session_repository.dart` + `data/drift_session_repository.dart` | changed | `logSet` stores kind / failure; `markSet(id, kind, failure)`; `lastNotes(exerciseIds, before)`; JSON row codec reads / writes `note`, `marks`; finish PRs from working sets (AC1, AC6, AC7, AC9) |
| `lib/data/sync/sync_codecs.dart` | changed | sets pulled without kind / failure read as working / false (AC9, AC10) |
| `lib/features/goals/domain/goal_rules.dart`, `lib/features/progress/domain/progress_rules.dart`, `lib/features/progress/domain/muscle_rules.dart`, `lib/features/notifications/domain/week_report.dart`, `lib/features/logger/data/providers.dart`, `lib/features/library/presentation/exercise_detail_screen.dart` | changed | use `forVolume` / `forStrength`; muscle sets skip warm-ups; best set is working only (AC3, AC4) |
| `lib/features/logger/presentation/set_kind_sheet.dart` | new | Working / Warm-up / Drop set + To failure, 48 dp; also inside the edit sheet (AC1) |
| `lib/features/logger/presentation/set_row.dart`, `edit_set_sheet.dart` | changed | long-press or the Set type button (48 dp) opens the sheet; labels "Warm-up", "Drop", "Failure", W-numbering; `markedSetText` (AC1, AC2, AC8) |
| `lib/features/logger/presentation/logger_screen.dart` | changed | per-exercise note field, "Last time: …" (AC6, AC7) |
| `lib/features/logger/presentation/summary_screen.dart` | changed | set types, failure, exercise notes (AC8) |
| `lib/features/library/presentation/exercise_detail_screen.dart` | changed | a workout with typed or flagged sets lists each set in words, else its best set (EXL-02); "Last note" (AC8) |
| `lib/app/l10n/app_en.arb` | changed | strings |
| `docs/architecture.md` | changed | sets[] gains kind, toFailure; rows gain note |

## Data

- `session_sets`: `kind` text not null default `'working'`, `to_failure` bool not null default
  false. Migration 19 → 20 adds both, so old sets read as working (AC9).
- `workout_sessions.exercises` JSON rows gain optional `note` and `marks`
  (`{"2": {"kind": "warmup", "failure": false}}`); missing = none.
- Firestore: the session document's `sets[]` gain `kind`, `toFailure`; rows gain `note`. Still
  one write per finished workout (NFR-10). Restoring an old document defaults both.

## Key decisions

- **One filter per meaning (AC3, AC4).** `forVolume(s)` = metrics set with `warmup: kind ==
  warmUp`; `forStrength(s)` = metrics set with `warmup: kind != working`. The metrics package
  already drops warm-ups from `e1rm` and `volume`, so no change in `lib/core/metrics`.
- **Muscle sets (AC3, AC4).** Warm-ups are skipped; drop sets count.
- **PRs (AC4, edge).** Only working sets can be a PR, and only working sets are history to
  beat. On screen PRs are recomputed, so a set turned into a warm-up loses its badge at once.
- **Ghost Set (AC5).** Last time's working sets drive the targets (all-top test included);
  a warm-up or drop set n comes back with last time's kind and values unchanged. Failure is
  not copied. The kind a set will log with = its mark on the row, else last time's kind at that
  set number, else working.
- **Numbering (AC2).** Display only: warm-ups count W1, W2 …; the others count 1, 2 … in
  order. `setNo` stays the position.
- **Pending sets (AC1).** Choosing a kind or failure on a pending set saves a mark on the
  workout row (`setExercises`); logging the set copies it onto the set.
- **Notes (AC6, AC7, edge).** Add / Edit note opens a dialog; Save writes it to the row at once,
  trimmed, cut to 500 characters with a message, empty removes. "Last time" = the note on that exercise in the last
  finished workout before this one that has one.
- **Last time's note (AC7, review).** Only the exercise's last finished workout counts; an older
  note doesn't come back.
- **Totals (AC3, review).** Reps and time totals on the summary leave warm-ups out too.
- **Finished workouts (non-goal).** The summary and history show kinds and notes read-only.

## Packages

- None new.

## Error handling

- A failed mark or note save shows a snackbar and keeps the old value on screen.

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| AC2–AC5, edges | `test/features/logger/domain/set_kinds_test.dart`, `ghost_test.dart` additions | unit |
| AC3, AC4, edge | `test/features/logger/domain/set_kind_stats_test.dart` (summary, goals, progress, weekly report), `muscle_sets_provider_test.dart` | unit |
| AC1, AC6, AC7, AC9, schema | `drift_session_repository_test.dart` additions, `app_database_test.dart` "v19 -> v20" | unit |
| AC10 | `sync_codecs_test.dart` round trip + old document | unit |
| AC1, AC2, AC5–AC7, NFR-06 | `test/features/logger/presentation/advanced_sets_test.dart` | widget |
| AC8 | `summary_screen_test.dart`, `exercise_detail_screen_test.dart` additions | widget |

## Risks

- Six places build metrics sets by hand today; missing one would count warm-ups. Each gets a
  test with a warm-up in it.
- The row JSON codec is hand-written; old rows without the new keys must decode (test).
