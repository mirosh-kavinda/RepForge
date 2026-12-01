# NFR-09: plan

Spec: ./spec.md (Approved)
Status: Approved (2026-12-01, delegated by the owner)

## Key decisions

- `recordError` gets an object whose text is only the error's type, never `recordFlutterError`: messages
  can hold body data (a database error prints its parameters) (AC2).
- Handlers are set before `runApp`; `CrashReporter` holds errors until told on or off (AC1, edge).
- Native collection is off in the manifest and Info.plist; Dart turns it on once the choice is read, on
  every start (AC3, AC7).
- Turning off disables collection, then deletes unsent reports; a first turning on deletes too, so a
  crash while off is never sent (AC5, edge).
- The choice is an `app_meta` key in `LocalDataWiper.keptMetaKeys`: it belongs to the phone (AC6).
- It waits on `Firebase.apps`, not on App Check succeeding.
- No Crashlytics Gradle plugin: it needs google-services.json, which is never committed. So
  `com.crashlytics.RequireBuildId` is false, or Crashlytics refuses to start. Dart stacks are readable;
  Java frames stay shortened (keep each release's `mapping.txt`).

## Files

`pubspec.yaml`, `lib/data/crash/crash_reporter.dart`, `lib/data/crash/crash_reports.dart`, `main.dart`,
`profile_screen.dart`, `local_data_wiper.dart`, `app_en.arb`, Android manifest, `values/crashlytics.xml`,
`raw/keep.xml`, `Info.plist`, docs.

## Packages

- firebase_crashlytics 6.0.0, pinned with the rest of the Firebase set.

## Verification

Manual, by the owner: no automated tests are written for this slice.

## Risks

- A crash before Firebase has started is not caught natively.
- Google Play's Data safety form must declare crash logs and the installation id.
