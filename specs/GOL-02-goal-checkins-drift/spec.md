# GOL-02: Goal check-ins and drift alerts

Status: Approved
Phase: P4 · Priority: v1.1 · Screens: 07 Goals, 01 Home (goal card), 21 Notifications centre

## Why

A projected date only helps if I notice when it slips. A weekly check-in records where each
goal stands, and an alert tells me when a goal starts drifting, while there is still time to
change the deadline or the target.

## User stories

- As a lifter, each week my goals are checked for me and I can see how they've moved.
- As a lifter, I'm told when a goal drifts and can adjust its deadline or target in one tap.

## Acceptance criteria

- **AC1** — Given an active goal, when the app first runs (open or in the background) on or
  after a Monday, then a check-in is recorded for the week just ended: its current value,
  projected date (or the GOL-01 reason there is none) and pace (On pace / Behind / Deadline
  passed / none). One per goal per week; weeks the app never ran are not filled in.
- **AC2** — Given a goal with check-ins, when I open Check-ins on its row, then I see them
  newest first: week, value in my unit, projected date or reason, pace in words.
- **AC3** — Given a goal with at least one check-in, then its row shows the change since the
  last one ("+2.0 kg since last check-in", "−0.6 kg since last check-in", "No change").
- **AC4** — Given the two latest check-ins of a goal, then it is drifting when either:
  (a) both have a projected date and the newer is 14 or more days later ("Projected 3 weeks
  later than last week"), or (b) the older was On pace and the newer is Behind ("Fell behind
  your deadline"). It stays drifting until a check-in no longer meets either rule.
- **AC5** — Given a drifting goal, then its row on Goals and its Home card show a "Drifting"
  badge with the reason in words (not colour alone), and two buttons: Adjust deadline and Edit
  target, each opening the goal editor on that field with the live projection.
- **AC6** — Given a goal becomes drifting at a check-in and goal alerts are on, then one local
  notification says "Your Bench Press goal is drifting" (or "Your body-weight goal is
  drifting"), with no numbers; tapping it opens Goals. Quiet hours delay
  it as other notifications; it is listed in the notifications centre. At most one per goal
  per week.
- **AC7** — Given Notifications settings, then a "Goal alerts" toggle (on by default) turns
  AC6 off and on; check-ins and badges continue either way.
- **AC8** — Given I edit a drifting goal's deadline or target, then the badge stays until the
  next check-in, but the row's projection and pace update at once.
- **AC9** — Given an achieved or deleted goal, then no new check-ins are made for it and no
  alert is sent; its existing check-ins stay with it (and return with Undo).
- **AC10** — Given check-ins, then they are kept with their goal on the phone and backed up,
  so a restore on a new phone brings the history back.
- **AC11** — Given no network, then all of the above works.

## Edge cases

- A goal created mid-week gets its first check-in the next Monday; drift needs two.
- A goal with no deadline can only drift by rule (a).
- The newer check-in has no projected date (not enough data / not on track): rule (a) can't
  apply; rule (b) can if a deadline exists.
- The phone's clock or time zone changes: the week is the phone's local Monday–Sunday.
- Several goals drift on one Monday: one notification each, each opening Goals.
- Sign-out clears check-ins with the goals, as for other user data.

## Constraints (NFRs that apply)

- NFR-02: offline. NFR-04: notification text has no weights or other values (it can show on
  the lock screen); no goal values in analytics.
- NFR-06: 48 dp buttons, 200 % text, status and reasons in words, numbers in tabular figures.
- NFR-10: at most one backup write per goal per week for check-ins.
- Projection only from the existing metrics formulas.

## Non-goals

- Workout or schedule suggestions ("add a chest day"); an Update plan button.
- Manual check-ins; filling in missed weeks; body fat, consistency or other goal types.
- Drift by stalled data or a reversed trend alone.

## Data touched

- Goal check-ins (new): goal, week, value, projected date or reason, pace; synced.
- Notification preferences: goal alerts on/off. Read: goals, finished sets, body snapshots.

## Open questions

- None.
