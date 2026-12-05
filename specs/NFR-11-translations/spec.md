# NFR-11: Sinhala and Tamil drafts

Status: Approved (2026-12-01, delegated by the owner)
Phase: P4 - Priority: v1.1 - Screens: all

## Why

English is a barrier for many people training in Sri Lanka. A draft lets a native speaker review in the
app itself.

## User stories

- As a reviewer, I use the app in Sinhala or Tamil before anyone else sees it.

## Acceptance criteria

- **AC1** - Given a normal build, then the app is in English on every phone, as before.
- **AC2** - Given a preview build and a phone set to Sinhala or Tamil, then every screen and
  planned notification is in that language.
- **AC3** - Given a string with no translation (symbols, units, names), then it shows in English.
- **AC4** - Given a translated string, then it has every placeholder of the English one.

## Edge cases

- Dates and Flutter's own buttons follow the language in a preview build.
- The word typed to delete an account stays DELETE, so no keyboard is locked out of it.
- A planned notification follows the language from the next time notifications are planned.
- Exercise names, weight units, PR and Body Snapshot stay as they are.

## Constraints (NFRs that apply)

- NFR-06: 200 % text in both scripts.

## Non-goals

- Turning a language on for users: only after a native speaker has checked it.
- A language setting in the app; translating exercise names and instructions.

## Decisions

- English only at launch; translations after.
- Sinhala and Tamil letters use the phone's own font.

## Data touched

- None.