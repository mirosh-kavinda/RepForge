import 'dart:io';

import 'package:path_provider/path_provider.dart';

// BOD-02: progress photos, private to the app. Android Auto Backup excludes
// this folder (res/xml/backup_rules.xml), so photos never leave the phone.
Future<Directory> photoFolder() async =>
    Directory('${(await getApplicationSupportDirectory()).path}/photos');

// SYN-03 exports hold everything the user has.
Future<Directory> exportFolder([Future<Directory> Function()? temp]) async =>
    Directory('${(await (temp ?? getTemporaryDirectory)()).path}/exports');

Future<void> deleteExports({Future<Directory> Function()? temp}) async {
  final dir = await exportFolder(temp);
  if (dir.existsSync()) await dir.delete(recursive: true);
}

Future<void> deletePhotoFolder() async {
  final dir = await photoFolder();
  if (dir.existsSync()) await dir.delete(recursive: true);
  await deleteCameraLeftovers();
}

// The camera plugin writes each shot to a temp file first (Android:
// cache/CAP*.jpg, iOS: tmp/camera/). Each is deleted after reading; this
// clears any a crash left behind, so no photo copy outlives its delete.
Future<void> deleteCameraLeftovers({Directory? temp}) async {
  try {
    final tmp = temp ?? await getTemporaryDirectory();
    if (!tmp.existsSync()) return;
    for (final f in tmp.listSync()) {
      final name = f.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      if (f is File && name.startsWith('CAP') && name.endsWith('.jpg')) {
        await f.delete();
      }
    }
    final ios = Directory('${tmp.path}/camera');
    if (ios.existsSync()) await ios.delete(recursive: true);
  } on Object {
    // Best effort: a leftover temp file must never block sign-out or capture.
  }
}
