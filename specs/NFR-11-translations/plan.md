# NFR-11: plan

Spec: ./spec.md (Approved)
Status: Approved (2026-12-01, delegated by the owner)

## Key decisions

- `appLocales` adds si and ta only with `--dart-define=PREVIEW_LANGUAGES=true`; a store build never sets
  it (AC1, AC2).
- gen-l10n fills missing strings from English (AC3).
- Notification texts resolve the phone's language the way the app does (AC2).

## Files

`app_si.arb`, `app_ta.arb`, `app_locale.dart`, `notifications/data/providers.dart`, `test/app/shell_test.dart`, FND-01 spec, docs.

## Verification

Placeholders compared by a script when drafted (AC4). The rest by hand.

## Risks

- The drafts are machine-written and may be wrong or unnatural.