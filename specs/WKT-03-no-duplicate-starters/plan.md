# WKT-03: plan

Spec: ./spec.md · Status: Approved (2026-12-05, delegated by the owner)

- `template_rules.dart` (pure): `starterCopiesToRemove(all, starters, inUse)`: groups workouts
  that match a starter exactly (ids ignored); keeps those in use, else the smallest id (UUID v7,
  the oldest); returns the rest (AC1, AC4).
- `template_repository.dart` / `drift_template_repository.dart`: `mergeStarterCopies()` reads
  in-use ids (active cycles' days, schedule day overrides, sessions) and soft-deletes the
  copies in one transaction; returns how many (AC1, AC2).
- `workout/data/providers.dart`: `templates` merges when a list holds starter twins (not while
  restoring; errors swallowed), and yields only when nothing was removed (AC2).
- `workouts_screen.dart`: watches the active cycle; "In <name>" chip and semantics (AC3).
- String: `workoutsInCycle` (en, si, ta). Fake repository implements the new method.
