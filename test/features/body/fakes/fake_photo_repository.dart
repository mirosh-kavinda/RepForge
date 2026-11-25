import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart';
import 'package:repforge/features/body/data/providers.dart';
import 'package:repforge/features/body/domain/photo_files.dart';
import 'package:repforge/features/body/domain/photo_repository.dart';
import 'package:repforge/features/body/domain/progress_photo.dart';

import 'fake_photo_camera.dart';
import 'fake_photo_files.dart';

class FakePhotoRepository implements PhotoRepository {
  FakePhotoRepository({
    List<ProgressPhoto> photos = const [],
    FakePhotoFiles? files,
    this.today,
  }) : files = files ?? FakePhotoFiles() {
    _photos = [...photos];
    for (final p in photos) {
      this.files.files[p.fileName] = Uint8List(1);
      this.files.files[p.thumbName] = Uint8List(1);
    }
  }

  final FakePhotoFiles files;
  final DateTime? today;
  late List<ProgressPhoto> _photos;
  final _changes = StreamController<void>.broadcast();
  bool ghostOn = true;
  PhotoPose last = PhotoPose.front;
  Object? failAdd;
  final added = <(PhotoPose, Uint8List)>[];

  List<ProgressPhoto> get photos => List.unmodifiable(_photos);

  List<ProgressPhoto> _sorted() =>
      [..._photos]..sort((a, b) => b.takenAt.compareTo(a.takenAt));

  @override
  Stream<List<ProgressPhoto>> watchAll() async* {
    yield _sorted();
    await for (final _ in _changes.stream) {
      yield _sorted();
    }
  }

  @override
  Future<ProgressPhoto> add(PhotoPose pose, Uint8List jpeg) async {
    if (failAdd case final e?) throw e;
    final id = 'new${_photos.length}';
    final stored = await files.write(id, jpeg);
    final day = today ?? DateTime.utc(2026, 11, 24);
    final p = ProgressPhoto(
      id: id,
      takenAt: day.add(Duration(hours: 9, minutes: _photos.length)),
      date: day,
      pose: pose,
      fileName: stored.fileName,
      thumbName: stored.thumbName,
    );
    added.add((pose, jpeg));
    _photos.add(p);
    last = pose;
    _changes.add(null);
    return p;
  }

  @override
  Future<void> delete(ProgressPhoto photo) async {
    _photos.removeWhere((p) => p.id == photo.id);
    await files.delete(
      StoredPhoto(fileName: photo.fileName, thumbName: photo.thumbName),
    );
    _changes.add(null);
  }

  @override
  Future<int> pruneMissing() async => 0;

  @override
  Stream<bool> watchGhostOn() async* {
    yield ghostOn;
    await for (final _ in _changes.stream) {
      yield ghostOn;
    }
  }

  @override
  Future<void> setGhostOn(bool on) async {
    ghostOn = on;
    _changes.add(null);
  }

  @override
  Future<PhotoPose> lastPose() async => last;
}

List<Override> photoOverrides(
  FakePhotoRepository repo,
  FakePhotoCamera camera,
) => [
  photoFilesProvider.overrideWith((ref) async => repo.files),
  photoRepositoryProvider.overrideWith((ref) async => repo),
  photoCameraFactoryProvider.overrideWithValue(() => camera),
];
