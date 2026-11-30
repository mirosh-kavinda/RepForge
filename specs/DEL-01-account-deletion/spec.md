# DEL-01: Delete my account and data

Status: Approved (owner, 2026-11-30)
Phase: P3 · Priority: MVP · Screens: 23

## Why

NFR-05 requires account deletion and the app has none. App stores generally require it for apps
with sign-in.

## User stories

- As a signed-in user, I can delete my account and everything I stored, from inside the app.
- As a guest, I can erase everything on this phone.

## Acceptance criteria

- **AC1** — Given Profile, then "Delete account and data" ("Delete my data" for a guest) is the last
  row, in the missed role, apart from the rest.
- **AC2** — Given I tap it, then a screen says in words what is deleted (backup, workouts, body data,
  goals, photos on this phone, sign-in), that it can't be undone, and offers Export first.
- **AC3** — Given that screen, then Delete stays disabled until I type DELETE.
- **AC4** — Given an account and no connection, then nothing is deleted and it says it needs one.
- **AC5** — Given a connection, then I confirm it's me with my sign-in provider before anything is
  deleted; cancelling deletes nothing.
- **AC6** — Given I confirmed, then backup stops first, every document under my user is deleted, then
  the sign-in, then everything on this phone (as at sign-out), and I land on Welcome.
- **AC7** — Given it fails part way, then the phone's data and my sign-in are kept, it says so, and
  trying again finishes the rest.
- **AC8** — Given a guest, then only the phone is erased, with no connection needed (an anonymous
  account is deleted too when online).

## Edge cases

- The app is closed while deleting: the next start offers to finish; backup stays stopped meanwhile.
- A second phone still signed in: its backup is refused and it must not re-create my documents.
- A workout in progress is erased too; the screen says so when there is one.
- Nothing may be left behind because a collection was added later: a test lists every synced kind.

## Constraints (NFRs that apply)

- NFR-04 owner-only rules unchanged. NFR-05. NFR-06 as every screen. No deletion reason in analytics.

## Non-goals

- Deleting from a web page. Deleting single kinds of data. Progress-photo cloud files (none exist).

## Data touched

- Everything under `users/{uid}`, the sign-in, every local user table, photos, account image cache.

## Decisions (owner, 2026-11-30)

- Deleted at once; no recovery period.
- From the app only; no server job.
- Both typing DELETE and confirming with the sign-in provider.
