import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../domain/photo_files.dart';

const thumbLongSide = 320;

// Off the UI isolate: decoding a 12 MP photo in Dart takes a moment (NFR-01).
Uint8List makeThumbnail(Uint8List jpeg) {
  final decoded = img.decodeImage(jpeg);
  if (decoded == null) throw const FormatException('Not an image');
  final upright = img.bakeOrientation(decoded);
  final portrait = upright.height >= upright.width;
  final small = img.copyResize(
    upright,
    width: portrait ? null : thumbLongSide,
    height: portrait ? thumbLongSide : null,
    interpolation: img.Interpolation.average,
  );
  return img.encodeJpg(small, quality: 80);
}

bool isNoSpace(FileSystemException e) {
  final code = e.osError?.errorCode;
  // ENOSPC on Android / iOS, ERROR_DISK_FULL / HANDLE_DISK_FULL on Windows.
  return code == 28 ||
      code == 112 ||
      code == 39 ||
      (e.osError?.message.toLowerCase().contains('no space') ?? false);
}

// BOD-02: app support storage is private to the app and not in the gallery
// (AC10). The original stays as captured; Flutter applies its EXIF rotation.
class IoPhotoFiles implements PhotoFiles {
  IoPhotoFiles(this._dir, {Future<Uint8List> Function(Uint8List)? thumbnail})
    : _thumbnail = thumbnail ?? ((b) => Isolate.run(() => makeThumbnail(b)));

  final Directory _dir;
  final Future<Uint8List> Function(Uint8List) _thumbnail;

  @override
  String pathOf(String fileName) =>
      '${_dir.path}${Platform.pathSeparator}$fileName';

  @override
  bool exists(String fileName) => File(pathOf(fileName)).existsSync();

  @override
  Future<StoredPhoto> write(String id, Uint8List jpeg) async {
    final stored = StoredPhoto(fileName: '$id.jpg', thumbName: '${id}_t.jpg');
    final thumb = await _thumbnail(jpeg);
    final written = <File>[];
    try {
      await _dir.create(recursive: true);
      for (final (name, bytes) in [
        (stored.fileName, jpeg),
        (stored.thumbName, thumb),
      ]) {
        // Written then renamed, so a reader never sees half a file.
        final tmp = File('${pathOf(name)}.tmp');
        written.add(tmp);
        await tmp.writeAsBytes(bytes, flush: true);
        final done = await tmp.rename(pathOf(name));
        written
          ..remove(tmp)
          ..add(done);
      }
      return stored;
    } on FileSystemException catch (e) {
      for (final f in written) {
        if (f.existsSync()) await f.delete();
      }
      if (isNoSpace(e)) throw const NoSpaceFailure();
      rethrow;
    }
  }

  @override
  Future<void> delete(StoredPhoto files) async {
    for (final name in [files.fileName, files.thumbName]) {
      final f = File(pathOf(name));
      if (f.existsSync()) await f.delete();
    }
  }

  @override
  Future<void> deleteAll() async {
    if (_dir.existsSync()) await _dir.delete(recursive: true);
  }
}
