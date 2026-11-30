import 'dart:typed_data';

class StoredPhoto {
  const StoredPhoto({required this.fileName, required this.thumbName});

  final String fileName;
  final String thumbName;
}

// Edge: the phone is full; nothing is left half written.
class NoSpaceFailure implements Exception {
  const NoSpaceFailure();
}

abstract interface class PhotoFiles {
  // Writes the photo (orientation baked in) and its thumbnail. Throws
  // NoSpaceFailure when storage is full; anything written is removed first.
  Future<StoredPhoto> write(String id, Uint8List jpeg);

  // Absolute path of a stored file, for Image.file.
  String pathOf(String fileName);

  bool exists(String fileName);

  Future<void> delete(StoredPhoto files);

  Future<void> deleteAll();
}
