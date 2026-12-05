# UI-11: plan

Spec: ./spec.md · Status: Approved (2026-12-05, delegated by the owner)

- String `fieldWithUnit` "{label} ({unit})"; body form fields and the goal target use it in
  `labelText`; the suffix stays (AC1).
- `goal_form_screen.dart`: reason line above Save, strings `goalNeedLift`, `goalNeedTarget` (AC2).
- `body_card.dart`: no card-level tap; a ghost "Body snapshots" button (`bodyHistoryTitle`)
  beside the other two (AC3).
- `schedule_screen.dart`: `CycleDayTile.onTap` opens `Routes.cycleEdit(cycle.id, day: i)`, the
  stored index; `CycleEditorScreen.openDay` opens that day's picker once after load (AC4,
  amended 2026-12-05).
