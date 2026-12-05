# LOG-07: plan

Spec: ./spec.md · Status: Approved (2026-12-05, delegated by the owner)

## Domain

- `WorkoutSession.lastSetAt` (nullable): when the latest set was logged. Filled by the
  repository from `session_sets.logged_at`; sets are already read ordered by it. (AC1, AC2)
- `logger_rules.dart`: `leftOpenAfter = Duration(hours: 3)`; `bool leftOpen(s, now)` uses
  `lastSetAt ?? startedAt`, and is false when that is after now. (AC1, edge: clock back)
- `SessionRepository.finish(id, {DateTime? endedAt})`: ends at `endedAt` or now. (AC3)

## Data

- `DriftSessionRepository._read` sets `lastSetAt`; `finish` writes `endedAt ?? now` and the
  outbox row as today, so one write. No schema change. (AC3, AC7)

## Presentation

- `left_open_sheet.dart`: modal bottom sheet; result enum finish / discard / keepGoing. Title,
  start line, last-set line, one primary (Finish at … or Discard it), Keep going. (AC2–AC5)
- `LoggerScreen`: after the first frame with a left-open session, show the sheet once per open;
  finish reuses `_finish(s, endedAt: s.lastSetAt)`, discard reuses the discard path without the
  second dialog. (AC3–AC5)
- `TodayCard`: under Resume, a line "Open since …" when left open. (AC6)
- Times: `DateFormat.MMMEd().add_jm()` for the start (a week-old workout needs the date),
  `jm` for the last set, by locale. Home re-checks on app resume and by a one-shot timer at
  the 3-hour mark. (AC6, from review)

## Fix (2026-12-05, AC8)

- `TodayCard`: `stale = inProgress != null && leftOpen(inProgress, now)`. On the rest branch, and
  on the training branch when today is not open (done, skipped, locked), a stale workout shows
  `homeLeftOpenNotice(name, openSince)` and a secondary `homeLeftOpenClose` button
  (`_startWorkout(a, null)` opens it; the logger shows the sheet) in place of Resume.
- Strings: `homeLeftOpenNotice`, `homeLeftOpenClose` in en, si, ta.

## Strings

`loggerLeftOpenTitle`, `loggerLeftOpenStarted`, `loggerLeftOpenLastSet`,
`loggerLeftOpenFinishAt`, `loggerLeftOpenDiscard`, `homeOpenSince` in en, si, ta.

## Tests

None written: the owner tests by hand. Existing fakes updated to compile.
