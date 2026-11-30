import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/local/database_provider.dart';
import '../../../data/local/photo_folder.dart';
import '../domain/body_repository.dart';
import '../domain/body_snapshot.dart';
import '../domain/photo_files.dart';
import '../domain/photo_repository.dart';
import '../domain/progress_photo.dart';
import 'camera_photo_camera.dart';
import 'drift_body_repository.dart';
import 'drift_photo_repository.dart';
import 'io_photo_files.dart';
import 'photo_camera.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
BodyRepository bodyRepository(Ref ref) =>
    DriftBodyRepository(ref.watch(appDatabaseProvider));

@riverpod
Stream<BodyProfile> bodyProfile(Ref ref) =>
    ref.watch(bodyRepositoryProvider).watchProfile();

// BOD-01 AC1, AC7: newest first.
@riverpod
Stream<List<BodySnapshot>> bodySnapshots(Ref ref) =>
    ref.watch(bodyRepositoryProvider).watchAll();

@riverpod
Future<BodySnapshot?> bodySnapshot(Ref ref, String id) =>
    ref.watch(bodyRepositoryProvider).byId(id);

// BOD-02. The folder comes from the platform, so these are async once.
@Riverpod(keepAlive: true)
Future<PhotoFiles> photoFiles(Ref ref) async {
  unawaited(deleteCameraLeftovers());
  return IoPhotoFiles(await photoFolder());
}

@Riverpod(keepAlive: true)
Future<PhotoRepository> photoRepository(Ref ref) async {
  final repo = DriftPhotoRepository(
    ref.watch(appDatabaseProvider),
    await ref.watch(photoFilesProvider.future),
  );
  // Once per run, before any screen lists photos.
  await repo.pruneMissing();
  return repo;
}

@riverpod
Stream<List<ProgressPhoto>> progressPhotos(Ref ref) async* {
  yield* (await ref.watch(photoRepositoryProvider.future)).watchAll();
}

@riverpod
Stream<bool> photoGhostOn(Ref ref) async* {
  yield* (await ref.watch(photoRepositoryProvider.future)).watchGhostOn();
}

// A new camera each time the capture screen opens; it closes it.
@riverpod
PhotoCamera Function() photoCameraFactory(Ref ref) => CameraPhotoCamera.new;

// AC11: warnings that wipe the phone mention photos only when there are some.
// Screens with such a warning watch it, so the dialog reads it at once; false
// until loaded, or when photos can't be read.
@riverpod
bool hasProgressPhotos(Ref ref) =>
    ref.watch(progressPhotosProvider).value?.isNotEmpty ?? false;
