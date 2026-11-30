# LOG-06: plan

Spec: ./spec.md (Approved)
Status: Approved

## Key decisions

- A nullable `effort` column on `workout_sessions`, schema v21 (AC3).
- `setNote` becomes `setReview(note, effort)`: one transaction, one outbox row (AC3, NFR-10).
- `effort` joins the fields a finished workout may still change, in `SessionCodec` and
  `firestore.rules` (AC4). Owner-only access is unchanged.
- Chips that wrap, each with its number and word, so it fits at 200 % text and isn't colour alone (AC1).

## Files

`app_database.dart`, `workout_session.dart`, `session_repository.dart`,
`drift_session_repository.dart`, `summary_screen.dart`, `sync_codecs.dart`, `export_files.dart`,
`firestore.rules`, `app_en.arb`.

## Verification

Manual, by the owner (2026-11-30): no automated tests are written for this slice.

## Risks

- **Deploy `firestore.rules` before shipping the app.** Under the old rules a changed effort, and any
  note change on a workout already backed up, is refused and set aside.
