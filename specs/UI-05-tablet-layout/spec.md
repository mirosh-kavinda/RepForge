# UI-05: Tablet layout

Status: Approved (2026-12-01, delegated by the owner)
Phase: P4 · Priority: v1.1 · Screens: all

## Why

On a tablet, phone screens stretch edge to edge: long lines, huge buttons, controls far apart.

## User stories

- As a tablet user, I read and tap in a comfortable width and see more of my day at once.

## Acceptance criteria

- **AC1** — Given a window at least 840 wide and 480 high, then the five tabs are in a rail at the side
  instead of the bottom, with names shown and the current one marked.
- **AC2** — Given a window at least 480 high, then a screen's content is at most 720 wide and centred.
- **AC3** — Given Home or Progress with at least 840 of room, then it shows two columns, at most 1080
  wide together.
- **AC4** — Given I rotate or resize the window, then the tab, open screen, unsaved form values and the
  running workout stay.
- **AC5** — Given a phone, upright or on its side, then nothing changes.

## Edge cases

- Large text or a low window: the rail scrolls.
- Split screen: the window's size counts, not the tablet's.
- Adding a photo and viewing one use the full width.
- The keyboard opening changes no layout.

## Constraints (NFRs that apply)

- NFR-06: 48 dp, 200 % text, not by colour alone. NFR-07: phone first.

## Non-goals

- List and detail side by side, a two-pane logger, locking rotation.

## Decisions

- A tablet narrower than 840 (most upright tablets) keeps the bottom bar, within thumb reach; the
  rule is the window's width, not its orientation (clarified 2026-12-04 after review).

## Data touched

- None.