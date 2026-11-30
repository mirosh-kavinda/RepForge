# LOG-04: tasks

Plan: ./plan.md · One commit `LOG-04: …` after T9 (no per-task commits).

- [x] T1 `session_sets.kind`, `to_failure`, schema 19 → 20; `SetKind`, `LoggedSet.kind / toFailure`, `SessionExercise.note / marks`; row JSON codec; repo `logSet` stores them, `markSet`, `lastNotes`; fake — test: `app_database_test.dart` "v19 -> v20", `drift_session_repository_test.dart` "LOG-04 …" (AC1, AC6, AC7, AC9)
- [x] T2 `set_kinds.dart`: forVolume, forStrength, setLabel, plannedMark — test: `test/features/logger/domain/set_kinds_test.dart` (AC2–AC5, edges) (parallel with T1)
- [x] T3 Ghost targets from working sets, warm-up / drop prefill, prSets working only; finish PRs — test: `ghost_test.dart` "LOG-04 …", repo finish case (AC3–AC5, edge)
- [x] T4 Every metric builder through forVolume / forStrength: summary, goals, progress e1RM and volume, muscle sets, week report, best e1RM, detail best set — test: `set_kind_stats_test.dart`, `muscle_sets_provider_test.dart` "LOG-04 …" (AC3, AC4)
- [x] T5 Sync: old session documents default kind / failure; round trip carries them — test: `sync_codecs_test.dart` (AC9, AC10)
- [x] T6 Logger UI: long-press / edit sheet kind + failure, labels and W-numbering, pending marks — test: `test/features/logger/presentation/advanced_sets_test.dart` (AC1, AC2, AC5)
- [x] T7 Logger exercise note + "Last time: …" — test: `advanced_sets_test.dart` "notes" (AC6, AC7)
- [x] T8 Summary and exercise history show kinds, failure, notes; NFR-06 pass; docs/architecture.md — test: `summary_screen_test.dart`, `exercise_detail_screen_test.dart` "LOG-04 …", NFR-06 cases (AC8)
- [x] T9 Run spec-reviewer against spec.md; fix gaps (row count with last time's warm-ups, shown numbers in the edit sheet and Log label, warm-ups out of reps / time totals, history lists typed sets, last workout's note only, no warm-up pre-fill; PR-to-warm-up and warm-ups-only finish tests); set LOG-04 Done
