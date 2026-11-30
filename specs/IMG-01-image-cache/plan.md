# IMG-01: plan

Spec: ./spec.md
Status: Approved

## Approach

Two named caches behind providers; every network image goes through one. The account cache joins
the existing sign-out wipe.

## Files

| Path | New / changed | Purpose |
|---|---|---|
| `lib/data/images/image_caches.dart` | new | caches, loaders, clearing (AC1-AC4) |
| `lib/features/library/data/exercise_images.dart` | changed | catalog cache (AC2) |
| `lib/features/auth/presentation/user_avatar.dart` | changed | account cache, initials on error (AC3, AC5) |
| `lib/features/auth/data/{providers,firebase_auth_repository}.dart`, `local_data_wiper.dart` | changed | wipe, no late re-emit (AC4) |
| `account_screen.dart`, `account_section.dart` | changed | photo only when chosen (edge) |

## Key decisions

- Separate caches: clearing the account's must not throw away the catalog's (AC4).
- Account downloads are buffered and revocable; clearing also removes the folder, because the package
  deletes only indexed files and lets downloads finish (AC4).
- The index lives in the cache folder: the package's default place is backed up (NFR-05).
- Catalog pictures are pinned to a commit, so they never go stale (AC2, NFR-10).
- Clearing memory drops every decoded image; they reload from disk (AC4).
- Progress photos stay `Image.file`: caching them would copy private files.

## Packages

- flutter_cache_manager: was transitive through cached_network_image; now direct, for the limits.

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| 1, 2, 4 | `test/data/images/image_caches_test.dart` | unit |
| 4 | `test/features/auth/data/firebase_auth_repository_test.dart` | unit |
| 3, 5 | `test/features/auth/presentation/user_avatar_test.dart` | widget |
