# BOD-03: plan

Spec: ./spec.md · Status: Approved (2026-12-05, delegated by the owner)

- `body_repository.dart` / `drift_body_repository.dart`: `saveDetails(sex, birthYear, heightCm)`
  writes the profile with its outbox row, then redoes the newest snapshot's saved results with
  `computeBodyResults` in the same transaction (AC2, AC3, AC5). No profile: nothing.
- `body_details_screen.dart` (new, route `/profile/about`): sex segmented, birth year, height
  fields like About you in onboarding; validation by `Measure.age` / `Measure.heightCm`; Save
  pops (AC2).
- `profile_screen.dart`: "About you" row in Training with the summary (AC1).
- `body_results.dart`: `BodyResultsList.onFixProfile`; a missing height or age note becomes a
  ghost button calling it (AC4). `body_card.dart` and `body_history_screen.dart` pass
  `context.push(Routes.bodyDetails)`.
- Strings: `profileAboutNone`, `profileFtIn` (en, si, ta).
- `test/features/body/fake_body_repository.dart`: implements `saveDetails` to compile.
