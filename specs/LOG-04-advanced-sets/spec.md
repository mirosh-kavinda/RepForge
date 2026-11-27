# LOG-04: Warm-up and drop sets, failure flag, exercise notes

Status: Approved
Phase: P4 · Priority: v1.1 · Screens: 02 Workout logger (and the LOG-05 summary)

## Why

Real sessions have warm-ups and drop sets. Logged as plain sets they inflate volume, fake PRs
and push the Ghost Set target around. I want to mark them, flag sets taken to failure, and
leave myself a note for next time.

## User stories

- As a lifter, I can mark a set as a warm-up or a drop set, so only my working sets drive my
  PRs, goals and next targets.
- As a lifter, I can flag a set I took to failure and see that later.
- As a lifter, I can write a note on an exercise and read it the next time I do it.

## Acceptance criteria

- **AC1** — Given a set in the logger (pending or done), when I long-press it or open its edit
  sheet, then I can choose Working, Warm-up or Drop set and turn "To failure" on or off; the
  change is saved at once. New sets are Working unless the Ghost Set copies a type (AC5).
- **AC2** — Given a warm-up or drop set, then its row shows the type in words ("Warm-up",
  "Drop"), not by colour alone; a set to failure shows "Failure". Warm-ups are numbered
  separately ("W1", "W2"); working and drop sets keep the set numbers.
- **AC3** — Given warm-up sets, then they are left out of workout volume, PRs, estimated 1RM
  (progress charts and goals), Ghost Set targets and sets per muscle. They still count as
  logged sets for "workout done".
- **AC4** — Given drop sets, then they count in workout volume and sets per muscle, but are
  never a PR, never an estimated-1RM point and never the Ghost Set target.
- **AC5** — Given last time's sets of an exercise included warm-ups or drop sets, when the
  exercise opens next time, then those sets come back pre-filled with the same type, in the
  same order; the Ghost target is worked out from working sets only. "To failure" is not
  copied.
- **AC6** — Given an exercise in the logger, when I add or edit its note, then it is saved with
  this workout at once; an empty note removes it.
- **AC7** — Given that exercise's last workout had a note, when it opens next time, then that
  note is shown under the exercise as "Last time: …" until I write a new one.
- **AC8** — Given a finished workout, then its summary and the exercise's history show each
  set's type and failure flag in words and each exercise's note.
- **AC9** — Given a workout logged before this slice, then all its sets read as Working, not to
  failure, with no notes; its stats do not change.
- **AC10** — Given no network, then all of the above works; types, flags and notes are part of
  the workout's one backup write.

## Edge cases

- A workout of only warm-ups: done for the day and the streak, volume 0, no PR.
- Changing a done set to Warm-up removes its PR at Finish; a PR already shown on screen goes.
- A drop set at the top of an exercise (no set before it) is allowed.
- A note is plain text up to 500 characters; longer text is cut with a message.
- Editing a finished workout's note from the summary (LOG-05) is the workout note, not an
  exercise note; exercise notes are edited only while logging.

## Constraints (NFRs that apply)

- NFR-02 offline; NFR-03 every change written on the phone at once.
- NFR-04: notes never go into analytics.
- NFR-06: 48 dp targets, 200 % text, types and flags in words.
- NFR-10: no extra cloud writes; it rides in the finished workout.

## Non-goals

- RPE or RIR; rest-pause, cluster or superset-specific set types.
- Set-level notes; notes on templates.
- Suggestions from failure flags (deloads, auto-regulation).
- Changing types on a finished workout.

## Data touched

- Logged sets: gain type (working / warm-up / drop) and to-failure.
- Workout exercises: gain an optional note. Read: last workout of the exercise.

## Open questions

- None.
