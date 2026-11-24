import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/local/database_provider.dart';
import '../domain/settings.dart';
import '../domain/settings_repository.dart';
import 'drift_settings_repository.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    DriftSettingsRepository(ref.watch(appDatabaseProvider));

// SET-01 AC2, AC4, AC5.
@Riverpod(keepAlive: true)
Stream<TrainingSettings> trainingSettings(Ref ref) =>
    ref.watch(settingsRepositoryProvider).watch();

// SET-01 AC8.
@riverpod
Stream<ReminderPref> reminderPref(Ref ref) =>
    ref.watch(settingsRepositoryProvider).watchReminder();

// Counts app resumes: the phone's time zone may have changed meanwhile, and
// reminders are fixed instants (AC8).
@Riverpod(keepAlive: true)
class ResumeTick extends _$ResumeTick {
  @override
  int build() {
    final listener = AppLifecycleListener(onResume: () => state++);
    ref.onDispose(listener.dispose);
    return 0;
  }
}
