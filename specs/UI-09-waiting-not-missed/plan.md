# UI-09: plan

Spec: ./spec.md · Status: Approved (2026-12-05, delegated by the owner)

- `today_card.dart`: the `homeMissed` line becomes `homeWaiting(count)` in `textSecondary`. (AC1)
- `cycle_strip.dart`: offset −1 with status missed: label the short weekday (`DateFormat.E`), plain tile
  colours (surface, textMuted, border). (AC2)
- `progress_screen.dart`: `RfColumns(start: [Strength, Volume, Adherence], end: [...])`. (AC3)
- `progress_charts.dart` `ProgressBarChart`: bottom titles with `DateFormat.MMMd`; label
  width and height measured with `TextPainter` (text scale, script), every Nth label from the
  `LayoutBuilder` width. (AC4, from review)
- Strings: `homeWaiting` (plural) in en, si, ta. `homeMissed` removed
  from en, si, ta when unused. (AC1, AC2)
- SCH-02 spec: AC8 points to UI-09 AC1.
- No tests written: the owner tests by hand.
