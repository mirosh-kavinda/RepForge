import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../local/app_database.dart';
import '../local/database_provider.dart';
import 'crash_reporter.dart';

part 'crash_reports.g.dart';

const crashReportsKey = 'crash.reports';

class CrashReportsPref {
  CrashReportsPref(this._db);

  final AppDatabase _db;

  Stream<bool> watch() =>
      (_db.select(_db.appMeta)..where((m) => m.key.equals(crashReportsKey)))
          .watchSingleOrNull()
          .map((m) => m?.value != 'false')
          .distinct();

  Future<void> set(bool on) => _db.writeMeta(crashReportsKey, '$on');
}

@Riverpod(keepAlive: true)
CrashReportsPref crashReportsPref(Ref ref) =>
    CrashReportsPref(ref.watch(appDatabaseProvider));

Duration? _noRetry(int retryCount, Object error) => null;

@Riverpod(keepAlive: true, retry: _noRetry)
Stream<bool> crashReportsOn(Ref ref) =>
    ref.watch(crashReportsPrefProvider).watch();

// [firebase] finishes once Firebase was tried. Changes are applied one at a
// time, so a quick off and on can't end the wrong way round.
void startCrashReports(ProviderContainer container, Future<void> firebase) {
  var last = firebase;
  bool? was;
  container.listen(crashReportsOnProvider, fireImmediately: true, (_, next) {
    if (next.isLoading && !next.hasError) return;
    final on = !next.hasError && (next.value ?? false);
    // Stop app reports now; the plugin follows.
    if (!on) CrashReporter.instance.decide(null);
    final turnedOn = on && was == false;
    was = on;
    last = last.then(
      (_) => _apply(on: on, turnedOn: turnedOn, stillOn: () => was == true),
    );
  });
}

Future<void> _apply({
  required bool on,
  required bool turnedOn,
  required bool Function() stillOn,
}) async {
  try {
    if (Firebase.apps.isEmpty) return CrashReporter.instance.decide(null);
    final crashlytics = FirebaseCrashlytics.instance;
    if (!on || kDebugMode) {
      await crashlytics.setCrashlyticsCollectionEnabled(false);
      await crashlytics.deleteUnsentReports();
      return CrashReporter.instance.decide(null);
    }
    if (turnedOn) await crashlytics.deleteUnsentReports();
    await crashlytics.setCrashlyticsCollectionEnabled(true);
    // Turned off meanwhile: the next change closes it.
    if (!stillOn()) return;
    CrashReporter.instance.decide(
      (e, stack) => crashlytics.recordError(
        e,
        stack,
        fatal: e.fatal,
        printDetails: false,
      ),
    );
  } on Object {
    CrashReporter.instance.decide(null);
    // The plugin keeps its last setting across launches: close it too.
    try {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
    } on Object {
      return;
    }
  }
}
