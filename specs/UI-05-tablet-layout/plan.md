# UI-05: plan

Spec: ./spec.md (Approved)
Status: Approved (2026-12-01, delegated by the owner)

## Key decisions

- Breakpoints are tokens in `RfSize`. Window size comes from `MediaQuery.sizeOf`, which ignores the
  keyboard (AC1, AC2).
- `RfPage` wraps whole screens in one place, the router; screens don't know about it (AC2).
- The widgets around a screen keep the same shape at every size, so its state survives (AC4).
- Screens opened with `Navigator.push` wrap themselves the same way (AC2).

## Files

`lib/app/widgets/rf_page.dart`, `lib/app/shell.dart`, `lib/app/router.dart`, `rf_scales.dart`,
`rf_theme.dart`, Home, Progress, the four `Navigator.push` call sites, docs.

## Verification

Manual, by the owner: no automated tests are written for this slice.

## Risks

- The margins beside the column don't scroll.