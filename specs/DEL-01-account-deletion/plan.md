# DEL-01: plan

Spec: ./spec.md (Approved)
Status: Approved

## Approach

An `AccountDeleter` runs the steps in a fixed order: online check, confirm it's me, mark, stop
backup, erase the cloud, delete the sign-in, wipe the phone. A marker in `app_meta` records how far
it got, so a closed app knows to offer to finish and the sync engine knows to stay quiet.

## Files

| Path | New / changed | Purpose |
|---|---|---|
| `lib/features/auth/domain/account_deletion.dart` | new | interface, outcomes (AC4–AC8) |
| `lib/features/auth/data/account_deleter.dart`, `deletion_providers.dart` | new | the steps (AC4–AC8) |
| `lib/data/sync/deletion_marker.dart` | new | stage + uid in `app_meta` (AC6, AC7, edge) |
| `lib/data/sync/remote_store.dart`, `lib/data/remote/firestore_remote_store.dart` | changed | `deleteAll` (AC6) |
| `lib/data/sync/sync_engine.dart`, `sync_scheduler.dart`, `providers.dart` | changed | stop, marker, account check (AC6, edges) |
| `lib/features/auth/{domain,data}/…auth_repository.dart` | changed | reauthenticate, delete sign-in, erase guest, account exists |
| `lib/features/auth/presentation/delete_account_screen.dart`, `pending_deletion_banner.dart` | new | AC2–AC5, AC7, edges |
| `profile_screen.dart`, `home_screen.dart`, `router.dart`, `rf_button.dart`, `app_en.arb` | changed | row, banner, route, danger button, strings (AC1) |

## Key decisions

- **Stop, then wait (AC6).** `SyncScheduler.stop()` makes the running backup stale and waits for it,
  so a batch in flight can't land after the erase.
- **Marker (AC7, edge).** `erasing` before the first delete, `leaving` once the cloud is empty
  and the sign-in is being deleted, `erased` if that is refused. While any
  marker exists the engine neither pushes nor pulls, whoever is signed in: the rows on the phone
  belong to the account being deleted. The local wipe removes it.
- **Sweep until empty (edge).** Collections are swept again until a pass finds nothing, and the
  sweep runs in pages of 200 with no order, so documents without `syncedAt` go too.
- **Server only.** The sweep reads from the server; the default falls back to an empty cache, which
  would look like an erased account.
- **Second phone (edge).** Rules stay as they are (NFR-04), but an ID token outlives its account by
  up to an hour. Each run first refreshes the token: a dead account ends it, and not knowing counts
  as offline. Refreshing emits a user change, so the scheduler ignores a user equal to the last one;
  discarding guest data reports signed-out first, so the sign-in after its wipe still starts a run.
- **No session, or another account.** Only `leaving` with no session at all (not merely an expired
  one) may go on to wipe the phone. Otherwise the person must sign in to that account, or use the
  existing Sign out, offered beside it, whose dialog says what stays behind. Skip is hidden on Sign
  in meanwhile, and discarding guest data keeps the marker of the account being signed in to.
- **Already gone.** A pending deletion whose account the server no longer knows skips confirming,
  which could never succeed, and wipes the phone.
- **One at a time.** The screen is outside the tabs, and a second `delete()` joins the first. The
  account is checked again before the marker moves on, so a sign-out meanwhile leaves no marker.
- **Guest (AC8).** A local guest id is stored before the anonymous account is deleted; one left beside
  a live session is cleared, so a crash between leaves a working guest.
- **Files.** The export folder joins the wipe, and every file wipe is repeated at a signed-out start.
- **Android backup (owner, 2026-12-01).** Google's cloud backup gets nothing, or reinstalling could bring
  back deleted data. A direct move to a new phone still copies it (not on Android 8).
- **Apple.** The authorization code from confirming is revoked before the sign-in is deleted.

## Packages

- None.

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| 4–8, edges | `test/features/auth/data/account_deleter_test.dart` | unit |
| 5, 6, 8 | `test/features/auth/data/firebase_auth_repository_test.dart` | unit |
| 6, edges | `test/data/sync/sync_engine_test.dart`, `sync_scheduler_test.dart` | unit |
| every kind (edge) | `test/data/sync/sync_codecs_test.dart` | unit |
| 1–5, 7, 8 | `test/features/auth/presentation/delete_account_screen_test.dart` | widget |
| erase | `test/data/remote/firestore_remote_store_test.dart` | unit |
| rules | `test/firestore_rules/rules.test.mjs` | emulator (CI) |

## Risks

- Only fakes are tested here: a real Firebase project and a phone are needed before release.
- `leaving` without a session is taken as "the sign-in went". If the request never reached the server
  (app closed, connection lost) and the session later ends, the phone is wiped with an empty
  account left. Its data is already gone.
- A photo file that can't be deleted is tried again at the next start only if nobody signed in or
  continued as guest before it; otherwise at the next sign-out.
- A write from a second phone between the last sweep and the sign-in's deletion could survive.
