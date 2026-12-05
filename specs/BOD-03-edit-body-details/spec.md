# BOD-03: Edit height, sex and birth year in Profile

Status: Approved (2026-12-05, delegated by the owner; from the usability review, N3, F7)
Phase: P4 · Priority: v1.1 · Screens: 06 Progress, 23 Profile

## Why

Height, sex and birth year can only be set in onboarding. Skip them once and BMI, BMR and TDEE
stay empty for good; the hint "Add your height in Profile" sends you to a screen with no such
field, and is plain text, not a way there
([review](../../docs/research/2026-12-05-usability-whole-app.md)).

## User stories

- As a lifter who skipped onboarding's questions, I can add my height, sex and birth year later.
- As a lifter whose BMI shows "—", the hint takes me to where I fix it.

## Acceptance criteria

- **AC1** — Given Profile, then Training has an "About you" row showing what is set (sex, birth
  year, height in my units), or "Add height, sex and birth year" when nothing is. Tapping it opens
  the About you screen.
- **AC2** — Given the About you screen, then sex (male, female, prefer not to say), birth year
  and height (cm, or ft and in for imperial) show the saved values, and Save keeps them. A value
  out of range or unreadable shows onboarding's message on that field and saves nothing. A
  cleared field saves as not set.
- **AC3** — Given a save, then the newest Body Snapshot's results are worked out again with the
  new details. Older snapshots keep the results they were saved with.
- **AC4** — Given "—" results whose note is "Add your height in Profile" or "Add your birth year
  in Profile" (Progress Body card or snapshot detail), and the profile still lacks that detail,
  then that note shows once under the results as a button that opens the About you screen. The
  rows keep their short note (several rows share one cause).
- **AC5** — Saved details back up like other profile changes.
- **AC6** — Given the Progress Body card (the newest snapshot) with results where BMI is under 12 or over 60, or FFMI over 32 (no likely body),
  then under the results a button "Unusual results? Check your height" opens the About you
  screen. The values still show (added 2026-12-05, review round 3 R4: 123 cm, likely a typo for
  173, gave BMI 43.6 and FFMI 40.1 with no word).

## Edge cases

- No profile yet (onboarding not done): Save does nothing.
- Imperial with feet only, or inches only: read as onboarding does.
- The newest snapshot came from onboarding (no saved results): nothing to redo; it is worked out
  on view already.
- Units changed in Profile: the screen shows height in the new units.
- AC6 and older snapshots: they keep their results (AC3), so the button is not shown there; it
  would never clear.
- AC6 from a mistyped weight or scale body fat: the same button shows; a new snapshot fixes it,
  and the height on About you lets the lifter rule the height out.

## Constraints

- NFR-06: 48 dp targets, labels on every field, 200 % text. Strings in en, with si and ta drafts.
- Body data never goes to analytics.

## Non-goals

- Editing goal or level; activity level (set on each snapshot).

## Data touched

- `user_profiles`: sex, birthYear, heightCm (existing columns, synced).
- `body_snapshots`: results of the newest one (synced).
