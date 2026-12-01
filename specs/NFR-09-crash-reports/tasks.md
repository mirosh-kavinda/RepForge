# NFR-09: tasks

Plan: ./plan.md · One commit for the slice · No automated tests: the owner tests by hand

- [x] T1 Package, native settings, reporter and handlers (AC1, AC2, AC7)
- [x] T2 Choice, kept through a wipe; Profile switch (AC3–AC6)
- [x] T2b Inline review against the spec; release APK built, both Android settings found in it (AC2, AC3, AC5)
- [ ] T3 Owner: turn on Crashlytics for the dev and prod Firebase projects
- [ ] T4 Owner, release build on a phone: a forced error shows in the console as a type and stack only;
  off sends nothing and survives restart and sign-out
