# UI-03: Progress, Goals, Notifications and Backup to the canvas

Status: Approved (2026-11-29: owner said "start rest", after UI-02 listed these screens)
Phase: P3 · Priority: MVP · Screens: 06, 07, 21, 24

## Why

These screens have their data but little hierarchy: the headline number, a goal's state and the
newest notification don't stand out.

## User stories

- As a lifter, I read my strength, a goal's state or my backup's state at a glance.

## Acceptance criteria

- **AC1** — Given Progress, then Goals and This week share a line while they fit. The
  sections keep their order (PRG-02 AC3).
- **AC2** — Given a strength trend, then its latest value is the section's headline, above the chart.
- **AC3** — Given an active goal, then its card shows its type and its pace as a chip in words (GOL-01
  AC5), unless it is drifting: GOL-02's badge says so already.
- **AC4** — Given the notifications centre, then entries are cards under Today, This week (the six
  days before) and Earlier, by the phone's date; empty groups are hidden.
- **AC5** — Given an entry, then its icon sits on a tint by type.
- **AC6** — Given Backup, then its state is a card with an icon: done, waiting, failed, or not set
  up; and a line says workouts save on the phone first.
- **AC7** — Given Backup, then Export my data opens export.

## Edge cases

- An entry dated after today (clock set back) is under Today.
- While restoring, Backup shows the waiting icon and not "Everything is backed up".
- "Everything is backed up" never shows before a first backup, or for guests and unverified accounts.
- Failed wins over waiting. Guests and unverified accounts read as not set up.

## Constraints (NFRs that apply)

- NFR-06: 48 dp, 200 % text, labels, light and dark; icons and colour never alone.

## Non-goals

- Counts on Backup, mobile-data and photo-backup switches, "Mark all read" (opening the centre
  already does), new notification types: they change data or rules. Photos already matches.

## Data touched

- Read only.
