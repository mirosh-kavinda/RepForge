# UI-10: plan

Spec: ./spec.md · Status: Approved (2026-12-05, delegated by the owner)

- `home_screen.dart`: a consumer; waits for `cycleTodayProvider` (value or error) before the
  `RfColumns` (AC2); text scale > 1.3 puts `TodayCard` before `CycleStrip` (AC1).
- `set_row.dart`: `open` flag; when false and not logged, a 48 dp row (label, target) that
  opens on tap and stays open (AC3). `shortSetText`: 0 kg on a non-bodyweight row with reps
  reads `loggerReps1` (AC5).
- `logger_screen.dart`: per exercise, the first set number without a logged set is `open`
  (AC3); Finish is `secondary` while `s.sets` is empty (AC4).
- No new strings. No tests: the owner tests by hand.
