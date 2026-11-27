# SYN-03: Export my data (CSV + JSON)

Status: Approved
Phase: P4 · Priority: v1.1 · Screens: 23 Profile and settings (24 Backup and sync)

## Why

My training history is mine. I want a copy I can open in a spreadsheet or move to another
app, without needing an account, a connection or anyone's permission.

## User stories

- As a lifter, I can export everything I've logged as one file and keep it where I like.
- As a lifter, I can open the export in a spreadsheet without converting anything.

## Acceptance criteria

- **AC1** — Given Settings, when I tap Export my data, then one .zip file is made on the phone
  and the phone's share sheet opens with it (save to Files or Drive, email, etc.). Its name
  carries the date: `repforge-export-2026-11-27.zip`.
- **AC2** — Given the zip, then it holds one CSV per kind of data with a header row:
  workouts, sets, body snapshots, goals, goal check-ins, workout templates, cycles, cycle days
  (day records), custom exercises and profile, plus one `repforge.json` with all of it.
- **AC3** — Given the sets CSV, then each row has the workout date, workout name, exercise
  name, set number, kg, reps, seconds, set type (working / warm-up / drop), to failure and PR;
  workouts carry their note and each exercise's note.
- **AC4** — Given my unit is lb, then weights appear in both columns, kg and lb (one decimal);
  body measurements in cm and in. Stored values are never changed.
- **AC5** — Given the JSON, then it holds every exported record with its id, `updatedAt` and
  an export format version, so another tool can read it back.
- **AC6** — Given CSV values, then dates are ISO 8601 (local date; times in UTC with `Z`),
  decimals use a dot, text with commas, quotes or line breaks is quoted, and the file is UTF-8
  so names in any language survive a spreadsheet.
- **AC7** — Given deleted records (soft-deleted), then they are not exported; a workout still
  in progress is not exported.
- **AC8** — Given no data yet, then the export still works and holds header-only CSVs.
- **AC9** — Given no network, or a guest with no account, then export works the same.
- **AC10** — Given a large history (2 years), then the export finishes within 10 seconds on a
  mid-range phone, with a progress indicator; leaving the screen cancels it, and the UI stays
  responsive.
- **AC11** — Given the share sheet is dismissed or sharing fails, then nothing is lost and a
  message says the export wasn't shared; the temporary file is removed.

## Edge cases

- A custom exercise deleted after it was used: its sets still show its name.
- Two exports on one day: the same name; each replaces the earlier temporary file.
- Low storage: the export stops with a message and removes its partial file.

## Constraints (NFRs that apply)

- NFR-05: data export.
- NFR-02: offline. NFR-04: nothing about the export (or its contents) goes to analytics.
- NFR-06: 48 dp, 200 % text, progress announced to screen readers.

## Non-goals

- Progress photos (phone only, large); import of an export; scheduled or automatic exports.
- Exporting to a server or emailing from the app; account deletion (separate slice).
- Notification log, settings that stay on the phone (theme, quiet hours).

## Data touched

- Read only: workouts and sets, body snapshots, goals and check-ins, templates, cycles and
  day records, custom exercises, profile. Writes one temporary file.

## Open questions

- None.
