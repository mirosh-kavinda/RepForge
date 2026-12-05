# BOD-03: tasks

Plan: ./plan.md · One commit for the slice · No automated tests: the owner tests by hand

- [x] T1 Repository: `saveDetails` with outbox; newest snapshot's results redone (AC2, AC3, AC5)
- [x] T2 About you screen and route; Profile row with summary; strings (AC1, AC2)
- [x] T3 Missing height / age notes open the screen (AC4); analyze clean
- [x] T4 spec-reviewer against spec.md; fixed: inches rounding, fix buttons only while the
      profile lacks the detail (AC4 reworded), age as on the snapshot day, no write when unchanged
- [ ] T5 Manual check by the owner: add height to an account without it, BMI appears on the
      newest snapshot; imperial entry; clear a field; the hint opens the screen
- [x] T6 Fix (2026-12-05, review round 3 R4, AC6): a likely-range check in core/metrics; "Check your height" under unlikely results;
      no unit test for `unlikelyBody` (owner's no-tests rule; CLAUDE.md asks 100 % for metrics)
- [x] T7 spec-reviewer against AC6; fixed: Body card only, as older snapshots keep their results
      and the button could never clear there; edge cases for weight and scale fat
- [ ] T8 Manual check by the owner: with 123 cm the button shows and opens About you; with 173 cm it is gone
