# PRG-03: tasks

Plan: ./plan.md · One commit `PRG-03: …` after T7 (no per-task commits).

- [x] T1 `muscle_rules.dart`: groups, counting, rounding, heat steps, ranking, summary, focus tip — test: `test/features/progress/domain/muscle_rules_test.dart` (AC1, AC2, AC4–AC6, edges)
- [x] T2 `muscleSetsProvider(from, to)` over finished sets + catalog muscles — test: `test/features/progress/data/muscle_sets_provider_test.dart` (AC1, AC3, edges)
- [x] T3 `BodyFigure` painter (front / back, per-muscle step) + `MuscleSection` (bars, under 10, legend, summary, empty, tip slot) + strings — test: `test/features/progress/presentation/muscle_section_test.dart` (AC4, AC5, AC7, NFR-06)
- [x] T4 Progress card "Sets per muscle · last 7 days" — test: `progress_screen_test.dart` "PRG-03 …" (AC3, AC7)
- [x] T5 Weekly report section + focus tip, follows week swipes — test: `week_report_screen_test.dart` "PRG-03 …" (AC3, AC6, AC7)
- [x] T6 NFR-06 pass (200 %, contrast both themes); docs/architecture.md — test: NFR-06 cases in T3–T5 files
- [x] T7 Run spec-reviewer against spec.md; fix gaps; set PRG-03 Done — reviewed, no correctness bugs; gaps fixed (bounded set query, in-progress / midnight / 200 % stacking tests, number column, legend wording and wrap, figure height token); AC7 and NFR-06 wording amended to match the build
- [x] Fix (2026-12-05, F3 of the screen ranking): a set counts once per group (AC2 amended);
      untested by hand: owner checks Legs after squats reads one per set
- [x] Fix (2026-12-05, N10 of the usability review): the focus tip says it picks among trained groups (AC6 wording amended); si/ta drafts carry the same prefix; untested by hand
- [x] Fix (2026-12-05, review round 3 R2): bars on one scale of at least 10 sets, with a 10-set mark once a group passes 10 (AC4 amended); spec-reviewer: mark had no height
      and hid in the orange fill, now taller than the bar; plan updated; untested by hand
- [x] Fix (2026-12-05, review round 3 R13): figure captions read "Front view" and "Back view"; untested by hand
