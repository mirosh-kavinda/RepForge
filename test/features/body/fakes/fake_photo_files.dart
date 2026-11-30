import 'dart:typed_data';

import 'package:repforge/features/body/domain/photo_files.dart';

class FakePhotoFiles implements PhotoFiles {
  final files = <String, Uint8List>{};
  Object? failNextWrite;

  @override
  Future<StoredPhoto> write(String id, Uint8List jpeg) async {
    if (failNextWrite case final e?) {
      failNextWrite = null;
      throw e;
    }
    final s = StoredPhoto(fileName: '$id.jpg', thumbName: '${id}_t.jpg');
    files[s.fileName] = jpeg;
    files[s.thumbName] = jpeg;
    return s;
  }

  @override
  String pathOf(String fileName) => '/fake/$fileName';

  @override
  bool exists(String fileName) => files.containsKey(fileName);

  @override
  Future<void> delete(StoredPhoto s) async {
    files
      ..remove(s.fileName)
      ..remove(s.thumbName);
  }

  @override
  Future<void> deleteAll() async => files.clear();
}
