# NTF-01: Notifications — streak nudge, weekly report, centre, quiet hours

Status: Approved
Phase: P3 · Priority: MVP · Screens: 01 Home (bell), 15 Rest day, 21 Notifications centre,
22 Weekly report, 23 Settings

## Why

A rolling cycle only works if I show up. A well-timed nudge saves a streak, a weekly
summary shows the habit is paying off, and quiet hours keep the app from becoming noise.

## User stories

- As a lifter, I'm nudged in the evening if today's workout isn't done yet and my streak is
  at stake.
- As a lifter, I get a short summary of last week every Monday.
- As a user, I can see what the app told me, choose which notifications I get, and when not.

## Acceptance criteria

- **AC1** — Given streak nudges on (default 19:00), a training day not yet done and a cycle
  streak of 1 or more, then at that time I get one notification naming the day and the
  streak ("Push day not done yet: keep your 12-day streak"; wording amended 2026-12-05, review
  round 3 R12: "still open" is LOG-07's word for a workout left open); none on rest days, none once the
  day is done, skipped or moved, none with no streak.
- **AC2** — Given weekly report on, then every Monday at 08:00 I get one notification
  summing up the previous Monday–Sunday ("Last week: 3 of 4 workouts, 2 PRs"); none for a
  week with nothing planned and nothing done.
- **AC3** — Given the weekly report notification or the centre entry, when I tap it, then
  the Weekly report screen opens on that week: workouts done of planned, total volume and the
  change from the week before, PRs, current streak, and body weight change if logged that week.
  Opened from Progress mid-week, it shows the week so far, with the previous week a swipe away.
  *Amended 2026-12-05 (usability review N1, N6; delegated by the owner):* a weigh-in this week
  with none before it to compare shows that weight, noted "First weigh-in, nothing to compare
  yet", never "Not logged". In a rolling cycle a missed day only waits (UI-09), so from the
  active rolling cycle's first day, "planned" is its pace instead of every waiting day: its
  training days ÷ its length × the week's days from then, halves rounded down, never below the
  workouts done in those days. Days before it (another cycle, or none) keep their own count. The
  same count shows on Home's week stat and in the Monday notification. Weekday cycles and Progress
  adherence are unchanged.
- **AC4** — Given a notification due inside quiet hours (default 22:00–06:00), then it
  arrives when quiet hours end, if it still applies; the rest timer is never held.
- **AC5** — Given the workout reminder (SET-01) and a streak nudge, then no more than 2
  nudges arrive in a day; the weekly report and rest timer don't count.
- **AC6** — Given Settings → Notifications, then I can turn each type on or off (workout
  reminder, streak nudge, weekly report, rest timer), set the streak nudge time and quiet
  hours (start, end, or off); changes reschedule what's coming at once.
- **AC7** — Given the bell on Home, when I tap it, then the centre lists the reminders,
  nudges and reports sent in the last 30 days, newest first, each with its time; unread ones
  are marked by a dot and the word "New"; the bell shows the unread count. Opening the centre
  marks them read. Tapping an entry opens what it's about (Home, Weekly report).
- **AC8** — Given notifications are blocked on the phone, then the centre and Settings say
  so with Open settings; the centre still lists what would have been sent.
- **AC9** — Given the phone is offline or restarted, then upcoming notifications still fire
  at the local times set. Given its time zone changes, then from the next time the app is
  opened they fire at the new zone's local times (until then, at the old zone's).

## Edge cases

- No active cycle: no streak nudge; the weekly report still sums up any workouts done.
- Workout finished between the nudge being scheduled and firing: the nudge doesn't fire.
- Quiet hours spanning midnight, and start = end (treated as off).
- Day changes from Swap / Skip / Move / Rest today (SCH-04) reschedule tonight's nudge.
- Sign-out clears the centre and cancels every scheduled notification.
- Body weight appears on the report screen only, never in a notification's text.

## Constraints (NFRs that apply)

- NFR-02: scheduled and shown on the phone; works fully offline.
- NFR-04: no health or body data in notification text or analytics.
- Accessibility: every control labelled; unread status not shown by colour alone; 200 % text.

## Non-goals

- Server push (FCM) and cross-device notifications; PR or goal notifications (GOL-02 alerts).
- Muscle heat map on the report (PRG-03). Per-weekday reminder times.
- Backing up notification settings or the centre: they stay on this phone.

## Data touched

- New, phone only: notification settings (per-type on/off, nudge time, quiet hours) and centre
  entries (type, time, target, read), kept 30 days.
- Read: cycle, day records, sessions and sets, body snapshots; SET-01 reminder setting.

## Open questions

- None.
