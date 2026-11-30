import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../../data/local/app_database.dart';
import '../../../data/local/photo_folder.dart';
import '../domain/data_exporter.dart';
import '../domain/export_data.dart';
import '../domain/export_files.dart';
import 'drift_export_reader.dart';

typedef ZipRunner = Future<Uint8List> Function(Uint8List Function() work);

Uint8List buildZip(ExportData data, DateTime exportedAt) {
  final zip = Archive();
  for (final MapEntry(:key, :value) in exportFiles(
    data,
    exportedAt: exportedAt,
  ).entries) {
    zip.addFile(ArchiveFile.bytes(key, utf8.encode(value)));
  }
  return ZipEncoder().encodeBytes(zip);
}

// Top level, so the closure sent to the isolate holds only plain data.
Uint8List Function() _work(ExportData data, DateTime at) =>
    () => buildZip(data, at);

class DriftDataExporter implements DataExporter {
  DriftDataExporter(
    this._db, {
    required Future<Directory> Function() tempDir,
    required DateTime Function() now,
    ZipRunner? run,
  }) : _tempDir = tempDir,
       _now = now,
       _run = run ?? Isolate.run;

  final AppDatabase _db;
  final Future<Directory> Function() _tempDir;
  final DateTime Function() _now;
  // AC10: building and zipping stay off the UI thread.
  final ZipRunner _run;

  @override
  Future<ExportFile> export({
    required void Function(double done) onProgress,
    required ExportCancel cancel,
  }) async {
    final dir = await exportFolder(_tempDir);
    final now = _now();
    final name = exportFileName(now.toLocal());
    final file = File('${dir.path}/$name');
    try {
      onProgress(0);
      final data = await DriftExportReader(_db).read(
        onStep: (n) => onProgress(0.6 * n / DriftExportReader.steps),
        cancel: cancel,
      );
      final bytes = await _run(_work(data, now));
      cancel.check();
      onProgress(0.9);
      // Edge: a second export the same day replaces the first.
      if (dir.existsSync()) await dir.delete(recursive: true);
      await dir.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
      cancel.check();
      onProgress(1);
      return (path: file.path, name: name);
    } on Object {
      // Edge low storage, and cancel: no partial file is left.
      await _delete(file);
      rethrow;
    }
  }

  @override
  Future<void> discard(ExportFile file) => _delete(File(file.path));

  Future<void> _delete(File f) async {
    try {
      if (f.existsSync()) await f.delete();
    } on FileSystemException {
      // The OS clears its temp folder anyway.
    }
  }
}
