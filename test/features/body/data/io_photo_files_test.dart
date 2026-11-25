import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:repforge/features/body/data/io_photo_files.dart';

Uint8List jpeg(int w, int h) => img.encodeJpg(
  img.Image(width: w, height: h)..clear(img.ColorRgb8(90, 90, 90)),
);

void main() {
  late Directory root;
  late Directory dir;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('rf_photos');
    dir = Directory('${root.path}/photos');
  });
  tearDown(() => root.delete(recursive: true));

  group('BOD-02 photo files', () {
    test('AC4 writes the photo and a 320 px thumbnail, no tmp left', () async {
      final files = IoPhotoFiles(dir, thumbnail: (b) async => makeThumbnail(b));
      final bytes = jpeg(600, 800);
      final s = await files.write('p1', bytes);

      expect(s.fileName, 'p1.jpg');
      expect(await File(files.pathOf(s.fileName)).readAsBytes(), bytes);
      final thumb = img.decodeJpg(
        await File(files.pathOf(s.thumbName)).readAsBytes(),
      )!;
      expect(thumb.height, thumbLongSide);
      expect(thumb.width, 240);
      expect(dir.listSync().where((f) => f.path.endsWith('.tmp')), isEmpty);
      expect(files.exists(s.fileName), isTrue);
    });

    test('NFR-01 landscape thumbnail is 320 wide', () {
      final t = img.decodeJpg(makeThumbnail(jpeg(800, 400)))!;
      expect((t.width, t.height), (320, 160));
    });

    test('thumbnail follows EXIF orientation', () {
      final src = img.Image(width: 400, height: 200)
        ..exif.imageIfd.orientation = 6;
      final t = img.decodeJpg(makeThumbnail(img.encodeJpg(src)))!;
      expect(t.height, greaterThan(t.width));
    });

    test(
      'AC9 delete removes both files; deleteAll removes the folder',
      () async {
        final files = IoPhotoFiles(dir, thumbnail: (b) async => b);
        final a = await files.write('a', jpeg(10, 10));
        final b = await files.write('b', jpeg(10, 10));
        await files.delete(a);
        expect(files.exists(a.fileName), isFalse);
        expect(files.exists(a.thumbName), isFalse);
        expect(files.exists(b.fileName), isTrue);

        await files.deleteAll();
        expect(dir.existsSync(), isFalse);
        await files.deleteAll();
      },
    );

    test('a bad image writes nothing', () async {
      final files = IoPhotoFiles(dir, thumbnail: (b) async => makeThumbnail(b));
      await expectLater(
        files.write('x', Uint8List.fromList([1, 2, 3])),
        throwsFormatException,
      );
      expect(
        dir.existsSync() ? dir.listSync() : const <FileSystemEntity>[],
        isEmpty,
      );
    });

    test('edge: a failed write leaves nothing behind', () async {
      final files = IoPhotoFiles(dir, thumbnail: (b) async => b);
      // The thumbnail's target name is a folder, so its rename fails.
      await Directory('${dir.path}/y_t.jpg').create(recursive: true);
      await expectLater(
        files.write('y', jpeg(10, 10)),
        throwsA(isA<FileSystemException>()),
      );
      expect(files.exists('y.jpg'), isFalse);
      expect(dir.listSync().where((f) => f.path.endsWith('.tmp')), isEmpty);
    });

    test('edge: a full disk is told apart from other errors', () {
      FileSystemException e(String m, int c) =>
          FileSystemException('write', 'p', OSError(m, c));
      expect(isNoSpace(e('No space left on device', 28)), isTrue);
      expect(
        isNoSpace(e('There is not enough space on the disk', 112)),
        isTrue,
      );
      expect(isNoSpace(e('Permission denied', 13)), isFalse);
    });
  });
}
