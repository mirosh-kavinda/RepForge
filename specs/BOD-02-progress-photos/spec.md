# BOD-02: Progress photos

Status: Approved (amended in review: missing-file and restore edges)
Phase: P4 · Priority: v1.1 · Screens: 20 Progress photos (compare), 25 Add progress photo (camera)

## Why

The scale and the tape miss what a lifter sees in the mirror. Photos taken in the same pose,
lined up against the last one, show change that numbers don't, and putting two side by side
with the weight and body fat of each day makes the change easy to read.

## User stories

- As a lifter, I take a front, side or back photo lined up with my last one in that pose.
- As a lifter, I compare any two photos of a pose with the weight and body fat of each day.
- As a lifter, I know my photos stay private on my phone.

## Acceptance criteria

- **AC1** — Given the Body card on Progress, then it has a Progress photos entry that opens
  screen 20. With no photos, screen 20 says "No progress photos yet" with Add photo.
- **AC2** — Given Add, when camera permission is granted, then a live camera opens titled with
  the chosen pose ("Front photo"), with Front / Side / Back choice (Front first time, then the
  last pose used), a shutter, switch camera and Close.
- **AC3** — Given a photo already exists in the chosen pose, then the latest one in that pose
  shows see-through over the live camera with "Line up with your last photo" and a Ghost
  overlay toggle naming that photo's date; turning it off hides it, and the choice is
  remembered. With no photo in that pose the toggle is not shown.
- **AC4** — Given the shutter, when I take a photo, then I see it with Retake and Save; Save
  stores it for today in that pose and returns to screen 20 showing it; Retake discards it.
  Several photos of one pose on one day are all kept.
- **AC5** — Given camera permission is denied, then the camera screen says the camera is off
  for RepForge with Open settings, and nothing else breaks; allowing it in settings and
  returning opens the camera.
- **AC6** — Given screen 20, then a Front / Side / Back choice filters it; the compare pair
  shows the first and the latest photo of that pose (oldest left), each with its date; below,
  all photos of that pose show newest first with dates.
- **AC7** — Given the compare pair, when I tap a side and then a thumbnail, then that side
  changes to that photo; the pair keeps oldest on the left. With one photo in the pose it shows
  alone with "Add another to compare".
- **AC8** — Given each photo of the pair, then the weight and body fat % of the Body Snapshot
  nearest its date (within 7 days) show as "77.0 → 74.2" and "17.1 → 14.6 %", in my units;
  a side without a snapshot in range shows "—", and the line is hidden if both are "—".
- **AC9** — Given a thumbnail, when I open it, then it shows full screen with date and pose and
  Delete; Delete asks to confirm, removes the photo from the phone and from the list.
- **AC10** — Given screen 20, then it says "Private to you. Kept on this phone only." Photos are
  stored only inside the app: not in the phone's gallery, never uploaded, never in analytics.
- **AC11** — Given photos on the phone, when I sign out (or a guest's data is discarded), then
  the sign-out warning also says progress photos are removed, and confirming deletes them.
- **AC12** — Given no network, then all of the above works.

## Edge cases

- Phone has no rear camera, or only one: switch camera hidden.
- App killed between shutter and Save: the photo is not kept.
- Phone storage full on Save: "Not enough space on this phone", nothing half saved.
- A photo's file is gone (e.g. the phone's own backup restored the app's data without the
  photos): it is dropped from the list when the app starts. Only its thumbnail missing: the
  tile shows a broken-image placeholder, opens to the photo with Delete, and is never chosen
  for the ghost or the default pair.
- Units changed later: the weight line re-renders in the new unit.
- Restoring on a new phone (SYN-02 or the phone's own backup) brings no photos; screen 20 is
  empty there.

## Constraints (NFRs that apply)

- NFR-02: offline. NFR-04/05: photos never leave the phone; deleting removes the file.
- NFR-06: 48 dp, 200 % text; every photo has a label with pose and date ("Front photo,
  21 November"); selected compare side shown by border and a "Selected" label, not colour only;
  numbers in tabular figures.
- NFR-01: screen 20 opens without loading full-size images (thumbnails).

## Non-goals

- Cloud backup or restore of photos (later slice, revisit with paid tier).
- Self-timer, import from the phone's gallery, slider / overlay compare.
- Traced body outline or pose detection; editing, cropping or filters.
- Sharing or exporting photos (SYN-03 exports records, not photos).

## Data touched

- Progress photos (new): date, pose, file on the phone, thumbnail; base columns; no outbox row.
- Read: Body snapshots (weight, body fat %), units setting. Settings: ghost overlay on/off,
  last pose.

## Open questions

- None.
