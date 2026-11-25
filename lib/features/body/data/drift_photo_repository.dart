import 'package:drift/drift.dart';

import '../../../core/ids.dart';
import '../../../data/local/app_database.dart';
import '../../../data/local/base_columns.dart';
import '../domain/photo_files.dart';
import '../domain/photo_repository.dart';
import '../domain/progress_photo.dart';

// BOD-02: phone only, so rows are written directly, never through the outbox.
class DriftPhotoRepository implements PhotoRepository {
  DriftPhotoRepository(this._db, this._files, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final PhotoFiles _files;
  final DateTime Function() _now;

  static ProgressPhoto _toPhoto(ProgressPhotoRow r) => ProgressPhoto(
    id: r.id,
    takenAt: r.takenAt,
    date: r.date,
    pose: PhotoPose.values.asNameMap()[r.pose] ?? PhotoPose.front,
    fileName: r.fileName,
    thumbName: r.thumbName,
  );

  @override
  Stream<List<ProgressPhoto>> watchAll() =>
      (_db.selectActive(_db.progressPhotos)
            ..orderBy([(p) => OrderingTerm.desc(p.takenAt)]))
          .watch()
          .map((rows) => rows.map(_toPhoto).toList());

  @override
  Future<ProgressPhoto> add(PhotoPose pose, Uint8List jpeg) async {
    final now = _now();
    final id = newId();
    // Files first: a row never points at a file that isn't there.
    final stored = await _files.write(id, jpeg);
    final photo = ProgressPhoto(
      id: id,
      takenAt: now.toUtc(),
      date: DateTime.utc(now.year, now.month, now.day),
      pose: pose,
      fileName: stored.fileName,
      thumbName: stored.thumbName,
    );
    try {
      await _db.transaction(() async {
        await _db
            .into(_db.progressPhotos)
            .insert(
              ProgressPhotosCompanion.insert(
                id: Value(id),
                updatedAt: photo.takenAt,
                takenAt: photo.takenAt,
                date: photo.date,
                pose: pose.name,
                fileName: stored.fileName,
                thumbName: stored.thumbName,
              ),
            );
        await _db.writeMeta(photosLastPoseKey, pose.name);
      });
    } catch (e) {
      await _files.delete(stored);
      // SQLITE_FULL: the database can't grow either (edge: storage full).
      if ('$e'.contains('SQLITE_FULL') || '$e'.contains('disk is full')) {
        throw const NoSpaceFailure();
      }
      rethrow;
    }
    return photo;
  }

  @override
  Future<void> delete(ProgressPhoto photo) async {
    final now = _now().toUtc();
    await (_db.update(
      _db.progressPhotos,
    )..where((p) => p.id.equals(photo.id))).write(
      ProgressPhotosCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    await _deleteFiles(photo);
  }

  // The row is already hidden; a file that won't go is left, not an error.
  Future<void> _deleteFiles(ProgressPhoto photo) async {
    try {
      await _files.delete(
        StoredPhoto(fileName: photo.fileName, thumbName: photo.thumbName),
      );
    } on Object {
      return;
    }
  }

  @override
  Future<int> pruneMissing() async {
    final rows = await _db.selectActive(_db.progressPhotos).get();
    final gone = [
      for (final r in rows)
        if (!_files.exists(r.fileName)) r.id,
    ];
    if (gone.isEmpty) return 0;
    final now = _now().toUtc();
    await (_db.update(_db.progressPhotos)..where((p) => p.id.isIn(gone))).write(
      ProgressPhotosCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    return gone.length;
  }

  @override
  Stream<bool> watchGhostOn() =>
      _db.watchMeta(photosGhostKey).map((v) => v != '0');

  @override
  Future<void> setGhostOn(bool on) =>
      _db.writeMeta(photosGhostKey, on ? '1' : '0');

  @override
  Future<PhotoPose> lastPose() async =>
      PhotoPose.values.asNameMap()[await _db.readMeta(photosLastPoseKey)] ??
      PhotoPose.front;
}
