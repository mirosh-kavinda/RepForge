import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/router.dart';
import 'data/crash/crash_reporter.dart';
import 'data/crash/crash_reports.dart';
import 'data/notifications/local_notifications.dart';
import 'data/sync/providers.dart';
import 'features/auth/data/providers.dart';
import 'features/goals/data/providers.dart';
import 'features/library/data/providers.dart';
import 'features/notifications/data/providers.dart';

void main() {
  CrashReporter.instance.install();
  LicenseRegistry.addLicense(() async* {
    for (final (font, file) in [
      ('Space Grotesk', 'OFL-SpaceGrotesk.txt'),
      ('Inter', 'OFL-Inter.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$file'));
    }
  });
  final container = ProviderContainer();
  runApp(
    UncontrolledProviderScope(container: container, child: const RepForgeApp()),
  );
  startCatalogImport(container);
  startAuth(container);
  startCrashReports(container, container.read(firebaseReadyProvider.future));
  // SET-01, NTF-01: notifications follow the plan while the app runs; a
  // tap opens what it's about.
  LocalNotifications.instance.onTap = (payload) =>
      openFromNotification(payload, container.read(routerProvider).go);
  LocalNotifications.instance.ready().ignore();
  container.listen(notificationSchedulerProvider, (_, _) {});
  // GOL-02: weekly goal check-ins, on any run of the app.
  container.listen(goalCheckInRecorderProvider, (_, _) {});
  // SYN-01: backs up and pulls in the background; the UI never waits on it.
  startSync(container);
}
