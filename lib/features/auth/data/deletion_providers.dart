import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/local/database_provider.dart';
import '../../../data/sync/deletion_marker.dart';
import '../../../data/sync/providers.dart';
import '../domain/account_deletion.dart';
import 'account_deleter.dart';
import 'providers.dart';

part 'deletion_providers.g.dart';

@Riverpod(keepAlive: true)
AccountDeletion accountDeletion(Ref ref) => AccountDeleter(
  auth: ref.watch(authRepositoryProvider),
  remote: ref.watch(remoteStoreProvider),
  marker: DeletionMarker(ref.watch(appDatabaseProvider)),
  backup: (
    stop: () => ref.read(syncSchedulerProvider).stop(),
    resume: () => ref.read(syncSchedulerProvider).resume(),
  ),
);

@riverpod
Stream<bool> deletionPending(Ref ref) =>
    ref.watch(accountDeletionProvider).watchPending().map((uid) => uid != null);
