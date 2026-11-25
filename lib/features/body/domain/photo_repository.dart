import 'dart:typed_data';

import 'progress_photo.dart';

abstract interface class PhotoRepository {
  // Active photos, newest first by takenAt.
  Stream<List<ProgressPhoto>> watchAll();

  // AC4: stored for today in that pose; the pose becomes the next default.
  Future<ProgressPhoto> add(PhotoPose pose, Uint8List jpeg);

  // AC9: the row is soft-deleted and both files removed.
  Future<void> delete(ProgressPhoto photo);

  // Edge: rows whose photo file is gone (restored by the phone's backup
  // without the files) are hidden. Returns how many.
  Future<int> pruneMissing();

  Stream<bool> watchGhostOn();
  Future<void> setGhostOn(bool on);

  Future<PhotoPose> lastPose();
}
