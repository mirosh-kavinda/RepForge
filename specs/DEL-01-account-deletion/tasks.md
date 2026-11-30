# DEL-01: tasks

Plan: ./plan.md · One commit for the slice

- [x] T1 Every synced kind is erased; owner may delete a finished workout — test: sync_codecs_test, rules.test.mjs (AC6, edge)
- [x] T2 Engine silent while marked; scheduler stop, account check, no repeat runs — test: sync_engine_test, sync_scheduler_test (AC6, edges)
- [x] T3 Repository: confirm, delete sign-in, erase guest, account exists — test: firebase_auth_repository_test (AC5, AC6, AC8)
- [x] T4 AccountDeleter — test: account_deleter_test (AC4–AC8)
- [x] T5 Screen, Profile row, Home banner, Backup line — test: delete_account_screen_test (AC1–AC5, AC7, AC8)
- [x] T6 Run spec-reviewer against spec.md; fix gaps
- [ ] T7 On a real Firebase project and phone: delete a Google, an email and a guest account
