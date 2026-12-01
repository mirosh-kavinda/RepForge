# NFR-09: Crash reports

Status: Approved (decision by the owner, 2026-12-01: crash reports only; on, with an off switch)
Phase: P3 · Priority: MVP · Screens: 23

## Why

The release gate asks for no P1 crash in the last 7 beta days, and nobody can see a crash today.

## User stories

- As the owner, I see the crashes beta users hit, without learning anything about their bodies.
- As a user, I can stop reports being sent from my phone.

## Acceptance criteria

- **AC1** — Given reports are on and the app is connected to a Firebase project, when an error nobody
  handled happens, then a report with the error's type and stack trace is sent, at once or when next
  online.
- **AC2** — Given an app error report, then it holds no error message, account id, name, email, route,
  or health or body data, and no custom value beyond the type the plugin repeats.
- **AC3** — Given a fresh install, then reports are on, for guests too.
- **AC4** — Given Profile → App, then "Crash reports" is a switch with words saying what is sent.
- **AC5** — Given I turn it off, then nothing more is sent and reports still waiting are deleted.
- **AC6** — Given I turned it off, when I restart, sign out or delete my data, then it stays off.
- **AC7** — Given a build with no Firebase settings, or a debug build, then nothing is sent and the
  app works as before.

## Edge cases

- An error before the app knows my choice is held (the first 10) until it does, then sent or dropped.
- My choice can't be read: nothing is sent this run.
- A crash while off is not sent after turning reports on.
- A picture that fails to load offline is not a crash.
- A crash inside Android or a plugin carries that system's own message, which the app can't change.

## Constraints (NFRs that apply)

- NFR-02: reporting never blocks a screen. NFR-04. NFR-06 as every screen.

## Non-goals

- Performance and Analytics (moved to later). Reporting errors the app already handles.
- Reports from iPhone are not checked until iPhone builds are set up.

## Data touched

- One phone-only setting; never synced, kept through sign-out.
