# BOD-02: plan

Spec: ./spec.md (must be Approved)
Status: Approved

## Approach

A phone-only `progress_photos` table (Drift, no outbox) plus two files per photo (full JPEG
and a small thumbnail) in a `photos/` folder in app support storage. The camera sits behind a
`PhotoCamera` port over the `camera` package and files behind a `PhotoFiles` port, so widget
tests use fakes. Pure rules in `domain/photo_rules.dart` pick the ghost, the default compare
pair and the nearest snapshot. New routes `/progress/photos`, `/progress/photos/add`,
`/progress/photos/:id`. A Progress photos button on the Body card.

## Files

| Path | New / changed | Purpose |
|---|---|---|
| `lib/data/local/app_database.dart` | changed | `ProgressPhotos` table; schema v17 → v18; meta keys `photos.ghost`, `photos.lastPose` |
| `lib/data/local/local_data_wiper.dart` | changed | takes extra wipe steps; photo files deleted with the rows (AC11) |
| `lib/features/body/domain/progress_photo.dart` | new | `ProgressPhoto` (freezed): id, takenAt, date, pose (front / side / back), fileName, thumbName; `PhotoPose` enum |
| `lib/features/body/domain/photo_repository.dart` | new | port: `watchAll`, `add(pose, bytes)`, `delete(id)`, `ghostOn`/`setGhost`, `lastPose`/`setLastPose` |
| `lib/features/body/domain/photo_files.dart` | new | port: `write(id, bytes) → (file, thumb)`, `exists`, `delete(id)`, `deleteAll`; `NoSpaceFailure` |
| `lib/features/body/domain/photo_camera.dart` | new | port: `open(lens)`, `lenses`, `capture → bytes`, `dispose`; `CameraDenied` failure |
| `lib/features/body/domain/photo_rules.dart` | new | `ghostFor(pose, photos, exists)`, `defaultPair`, `orderPair`, `nearestSnapshot(date, snapshots, 7 d)`, `pairStats` (AC3, AC6–AC8, edges) |
| `lib/features/body/data/drift_photo_repository.dart` | new | rows + files; files written before the row, row removed before the files (AC4, AC9, edges) |
| `lib/features/body/data/io_photo_files.dart` | new | `dart:io` under app support `photos/`; thumbnail (320 px long side, JPEG 80) and EXIF orientation baked in an isolate with `image` (AC4, NFR-01) |
| `lib/features/body/data/camera_photo_camera.dart` | new | `camera` package adapter; maps `CameraAccessDenied*` to `CameraDenied` (AC2, AC5) |
| `lib/features/body/data/providers.dart` | changed | photo repository, files, camera, photos stream, pair state |
| `lib/features/body/presentation/photos_screen.dart` | new | screen 20: pose filter, compare pair with side select, stats line, grid, privacy line, empty state (AC1, AC6–AC8, AC10) |
| `lib/features/body/presentation/photo_capture_screen.dart` | new | screen 25: preview, ghost at 35 % + toggle, pose choice, shutter, switch, close, review Retake / Save, denied state + Open settings, re-check on resume (AC2–AC5) |
| `lib/features/body/presentation/photo_view_screen.dart` | new | full screen with date, pose, Delete + confirm (AC9) |
| `lib/features/body/presentation/photo_tile.dart` | new | thumbnail with label and broken-file placeholder (edges, NFR-06) |
| `lib/features/body/presentation/body_card.dart` | changed | Progress photos button (AC1) |
| `lib/features/auth/presentation/account_section.dart` | changed | body adds "Progress photos on this phone will be deleted." when any exist (AC11) |
| `lib/features/auth/data/providers.dart` | changed | wiper gets `photoFiles.deleteAll` |
| `lib/app/router.dart`, `lib/app/l10n/app_en.arb` | changed | routes, strings |
| `android/app/src/main/AndroidManifest.xml`, `res/xml/backup_rules.xml`, `res/xml/data_extraction_rules.xml` | changed / new | `CAMERA` use; exclude `photos/` from Android Auto Backup (AC10) |
| `ios/Runner/Info.plist` | changed | `NSCameraUsageDescription` |
| `pubspec.yaml` | changed | `camera`, `image`, `path_provider` |
| `docs/architecture.md` | changed | ProgressPhoto row → phone only; note; packages |

## Data

- `progress_photos`: `SyncedTable` columns + taken_at (UTC), date (local calendar day, UTC
  midnight like body snapshots), pose (text enum), file_name, thumb_name. Never gets outbox
  rows, so the sync engine and restore never see it; Firestore rules unchanged. Index
  (pose, date). Wiped by `LocalDataWiper` like every user table.
- Files: `<appSupport>/photos/<id>.jpg`, `<id>_t.jpg`.
- `app_meta`: `photos.ghost` (`1`/`0`, default on), `photos.lastPose`.

## Key decisions

- **Phone only (AC10, AC11).** App support storage is app-private and not scanned by the
  gallery. Android Auto Backup excludes `photos/` (otherwise app files go to the user's Google
  Drive). No outbox row, no analytics event names a photo.
- **Save order (AC4, edges).** Capture holds bytes in memory; nothing is written until Save,
  so a kill before Save keeps nothing. Save writes both files (to `.tmp`, then rename), then the
  row; a write failure deletes what was written and shows the out-of-space message on
  `FileSystemException` with ENOSPC / "No space".
- **Delete (AC9).** Soft-deletes the row (base-column rule) and deletes both files at once; the
  row keeps no image. No Undo, since the file is gone (the spec asks for a confirm).
- **Ghost (AC3, edges).** Latest active photo in the pose whose file exists, drawn over the
  preview at 35 % opacity, `BoxFit.cover` like the preview so they line up. The ghost is
  mirrored when the front lens is live (its preview is mirrored, its capture is not); checked
  on a phone (manual).
- **Pose default (AC2).** `photos.lastPose`, else front; saved on Save.
- **Compare pair (AC6, AC7).** Default: oldest and newest of the pose (by takenAt). Tapping a
  side selects it ("Selected" label + border); a thumbnail then replaces that side;
  `orderPair` puts the older on the left. Pair state is per pose, screen-local, reset when the
  pose list changes so a deleted photo never stays in the pair.
- **Stats (AC8).** `nearestSnapshot`: active snapshot with smallest |date difference| ≤ 7 days,
  ties to the earlier. Weight via `lib/core/metrics/units.dart`; body fat from saved results
  (onboarding rows worked out on view, as BOD-01). Line hidden when both sides lack a value.
- **Permission (AC5).** No permission package: `camera` raises access-denied on open; the
  screen shows the denied state with `app_settings` Open settings and retries `open` on
  `AppLifecycleState.resumed`.
- **Thumbnails (NFR-01).** Grid and pair use thumbnails (`Image.file` with `cacheWidth`); the
  full file loads only in the full-screen view.

## Packages

- `camera` — live preview needed for the ghost overlay; `image_picker` (listed in
  architecture.md, not yet added) only opens the system camera, which can't overlay.
- `image` — pure-Dart resize / orientation for thumbnails, runs in an isolate, testable.
- `path_provider` — already transitive; made direct for the app support folder.
- `app_settings` (existing) — Open settings.

## Error handling

- Camera fails to open (not denied): "Camera unavailable" with Try again.
- Save fails: snackbar with the message; the review stays so the user can retry.
- Missing file: placeholder tile with Delete; skipped for ghost and the default pair.

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| AC3, AC6–AC8, edges | `test/features/body/domain/photo_rules_test.dart` | unit |
| AC4, AC9, AC11, schema | `test/features/body/data/drift_photo_repository_test.dart` (temp dir + in-memory DB), `test/data/local/app_database_test.dart` "v17 -> v18", `local_data_wiper_test.dart` | unit |
| AC4, NFR-01 | `test/features/body/data/io_photo_files_test.dart` (thumbnail size, orientation, tmp cleanup, no-space) | unit |
| AC1, AC6–AC8, AC10, NFR-06 | `test/features/body/presentation/photos_screen_test.dart` | widget |
| AC2–AC5, NFR-06 | `test/features/body/presentation/photo_capture_screen_test.dart` (fake camera) | widget |
| AC9 | `test/features/body/presentation/photo_view_screen_test.dart` | widget |
| AC11 | `test/features/auth/presentation/account_section_test.dart` "sign-out mentions photos" | widget |
| AC12 | all of the above run without network fakes | — |
| Manual | capture, ghost line-up both lenses, denied → settings → back, on a phone | device |

## Risks

- `camera` preview aspect differs per phone; ghost and preview both use cover-fit of the same
  aspect, but a ghost taken on another lens aspect may be cropped differently. Accepted.
- iOS device backups (iCloud / Finder) include app support files; that is the user's own
  device backup, not RepForge uploading. Excluding needs native code; left for the cloud slice.
- Large captures (12 MP) in memory during review: about 3–5 MB JPEG, fine.

## Build notes

- `PhotoCamera` lives in `body/data/photo_camera.dart`, not `domain/`: it returns a preview
  widget, and `domain/` has no Flutter imports. `ProgressPhoto` is a plain class like
  `BodySnapshot` (no freezed needed).
- The camera route is top-level `/photos/add` (full screen, no tab bar); list and view are
  `/progress/photos` and `/progress/photos/:id`.
- AC11: `hasProgressPhotos` (sync bool) is watched by Profile and the sign-in screens, so the
  sign-out and guest-data dialogs read it at once and never wait on storage. The guest-data
  dialog gets the photo line too.
- `resultsOf` moved to `body_rules.dart` (shared by Body history and the compare stats).
- The camera is closed when the app goes inactive and opened again on resume (also how a
  permission granted in settings takes effect, AC5).

## Review follow-ups

- The camera plugin's temp copy of each shot is deleted right after reading; leftovers from a
  crash (Android `cache/CAP*.jpg`, iOS `tmp/camera/`) are swept once per run and on sign-out.
- AC4: the capture route returns the saved pose; screen 20 switches to it with the default
  pair, so the new photo shows.
- AC7: picking the photo already on the other side only clears the selection.
- Android Auto Backup still includes the database, so rows can come back without files: rows
  whose photo file is gone are hidden once per run (spec edge amended). A missing thumbnail
  alone keeps the placeholder tile.
- SQLITE_FULL on the insert maps to the no-space message; file-delete failures never stop a
  delete or sign-out (the rows go first).

