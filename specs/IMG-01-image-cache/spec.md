# IMG-01: Every network image is cached on the phone

Status: Approved (2026-11-29: owner asked for cached_network_image everywhere images are loaded)
Phase: P3 · Priority: MVP · Screens: 14, 23, 09b

## Why

The account photo is loaded again each run and is missing offline. Exercise pictures use a default
cache that drops them after 200 files or 30 days, so EXL-02 AC6 ("kept on the phone") doesn't hold.

## User stories

- As a lifter, pictures I have seen show at once, also with no signal.
- As someone who signs out, my photo does not stay on the phone.

## Acceptance criteria

- **AC1** — Given any image from the network, then it is loaded through the app's image caches and
  nothing in the app loads one directly.
- **AC2** — Given an exercise picture loaded once, then it shows offline later; the cache holds the
  whole catalog (over 1,700 pictures) and keeps a picture for a year after it was last used.
- **AC3** — Given my account photo loaded once, then it shows offline later.
- **AC4** — Given sign-out or a wipe of my data, then my account photo is removed from the phone
  (disk and memory); exercise pictures stay.
- **AC5** — Given a picture that can't be loaded, then initials (photo) or the offline text
  (exercise) shows, as before.

## Edge cases

- The phone is low on storage: it may clear cached pictures itself; they load again when online.
- Clearing the cache fails or is cut short: sign-out still completes, and it is cleared on the next
  start while signed out.
- A photo still downloading at sign-out never reaches the phone.
- The photo's address is not in the phone's backup either.
- "Use my name and photo" off: the photo is not loaded at all, nor before the choice is known. A
  photo cached earlier stays until sign-out.

## Constraints (NFRs that apply)

- NFR-02 offline. NFR-05 nothing of mine stays after sign-out. NFR-10 no repeat downloads.

## Non-goals

- Progress photos: they are private files already on the phone, never downloaded for display, so
  they stay out of any image cache. Bundled illustrations. Preloading the catalog.

## Data touched

- Image files in the app's cache folders only.
