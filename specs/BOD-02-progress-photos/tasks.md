# BOD-02: tasks

Plan: ./plan.md · One commit `BOD-02: …` after T10 (no per-task commits).

- [x] T1 Packages (`camera`, `image`, `path_provider`); Android camera use + backup exclusion rules; iOS camera usage string — test: `flutter analyze` clean, `flutter build apk --debug` (AC10)
- [x] T2 `progress_photos` table, schema v17 → v18; `ProgressPhoto` model, `PhotoPose` — test: `app_database_test.dart` "v17 -> v18" (AC4)
- [x] T3 `photo_rules.dart`: ghostFor, defaultPair, orderPair, nearestSnapshot, pairStats — test: `test/features/body/domain/photo_rules_test.dart` (AC3, AC6–AC8, edges)
- [x] T4 `PhotoFiles` port + `IoPhotoFiles` (tmp + rename, thumbnail 320 px, orientation, no-space failure, deleteAll) — test: `test/features/body/data/io_photo_files_test.dart` (AC4, AC9, NFR-01, edges)
- [x] T5 `PhotoRepository` + `DriftPhotoRepository` (add, delete soft row + files, ghost and last-pose meta, no outbox) + providers; wiper deletes photo files — test: `test/features/body/data/drift_photo_repository_test.dart`, `local_data_wiper_test.dart` "photo files" (AC4, AC9, AC11)
- [x] T6 `PhotoCamera` port + `camera` adapter (lenses, denied mapping) + fake — test: covered by T7 widget tests with the fake (AC2, AC5)
- [x] T7 Capture screen 25: preview, pose choice, ghost 35 % + toggle (mirrored on front lens), shutter → review Retake / Save, switch, close, denied + Open settings + resume retry, unavailable + Try again — test: `test/features/body/presentation/photo_capture_screen_test.dart` (AC2–AC5, NFR-06)
- [x] T8 Photos screen 20 + full view + routes + Body card button: pose filter, pair with side select, stats line, grid, privacy line, empty state, missing-file tile, Delete + confirm — test: `photos_screen_test.dart` (incl. AC9 view and delete) (AC1, AC6–AC10, NFR-06)
- [x] T9 Sign-out warning mentions photos when any exist; docs/architecture.md — test: `test/features/auth/presentation/account_widgets_test.dart` "BOD-02 AC11 …" (sign-out and guest-data dialogs) (AC11)
- [ ] T10 Run spec-reviewer against spec.md; fix gaps; set BOD-02 Done (manual: capture and ghost line-up both lenses, denied → settings → back, on a phone) — reviewed; gaps fixed (plugin temp copies deleted + swept, AC4 returns to the saved pose, AC7 same-photo tap, rows without files hidden after a backup restore, SQLITE_FULL → no space, file-delete errors never block); spec edges amended; Done waits on the manual phone check
