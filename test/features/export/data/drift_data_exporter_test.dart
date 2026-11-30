import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/data/local/app_database.dart';
import 'package:repforge/features/export/data/drift_data_exporter.dart';
import 'package:repforge/features/export/domain/data_exporter.dart';

Future<Uint8List> inline(Uint8List Function() work) async => work();

void main() {
  late AppDatabase db;
  late Directory tmp;
  final now = DateTime.utc(2026, 11, 27, 12);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    tmp = Directory.systemTemp.createTempSync('rf_export');
  });
  tearDown(() async {
    await db.close();
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  DriftDataExporter exporter({ZipRunner? run}) => DriftDataExporter(
    db,
    tempDir: () async => tmp,
    now: () => now,
    run: run ?? inline,
  );

  Directory exports() => Directory('${tmp.path}/exports');

  group('SYN-03 exporter', () {
    test('AC1 one dated zip holding every file; AC8 with no data', () async {
      final progress = <double>[];
      final f = await exporter().export(
        onProgress: progress.add,
        cancel: ExportCancel(),
      );
      expect(f.name, 'repforge-export-${_date(now.toLocal())}.zip');
      final zip = ZipDecoder().decodeBytes(File(f.path).readAsBytesSync());
      expect(
        zip.files.map((x) => x.name),
        containsAll(['sets.csv', 'repforge.json']),
      );
      expect(zip.files, hasLength(11));
      final sets = utf8.decode(zip.findFile('sets.csv')!.content);
      expect(sets.split('\r\n').where((l) => l.isNotEmpty), hasLength(1));
      expect(progress.first, 0);
      expect(progress.last, 1);
    });

    test('edge a second export the same day replaces the first', () async {
      final a = await exporter().export(
        onProgress: (_) {},
        cancel: ExportCancel(),
      );
      File('${exports().path}/old.zip').writeAsStringSync('x');
      final b = await exporter().export(
        onProgress: (_) {},
        cancel: ExportCancel(),
      );
      expect(b.path, a.path);
      expect(exports().listSync(), hasLength(1));
    });

    test('AC10 cancel leaves no file', () async {
      final cancel = ExportCancel();
      await expectLater(
        exporter(
          run: (work) async {
            cancel.cancel();
            return work();
          },
        ).export(onProgress: (_) {}, cancel: cancel),
        throwsA(isA<ExportCancelled>()),
      );
      expect(
        exports().existsSync()
            ? exports().listSync()
            : const <FileSystemEntity>[],
        isEmpty,
      );
    });

    test('edge a failed write leaves no partial file and says so', () async {
      await expectLater(
        exporter(
          run: (_) async => throw const FileSystemException('No space left'),
        ).export(onProgress: (_) {}, cancel: ExportCancel()),
        throwsA(isA<FileSystemException>()),
      );
      expect(
        exports().existsSync()
            ? exports().listSync()
            : const <FileSystemEntity>[],
        isEmpty,
      );
    });

    test('AC11 discard removes the temporary file', () async {
      final e = exporter();
      final f = await e.export(onProgress: (_) {}, cancel: ExportCancel());
      await e.discard(f);
      expect(File(f.path).existsSync(), isFalse);
      // Twice is fine.
      await e.discard(f);
    });

    test('AC10 two years of training exports within 10 s, off the UI '
        'isolate', () async {
      final start = DateTime.utc(2024, 11, 27);
      await db.batch((b) {
        for (var i = 0; i < 416; i++) {
          final day = start.add(Duration(days: i * 7 ~/ 4));
          final id = 'w$i';
          b.insert(
            db.workoutSessions,
            WorkoutSessionsCompanion.insert(
              id: Value(id),
              name: 'Push',
              exercises: jsonEncode([
                for (var r = 0; r < 5; r++)
                  {'id': 'r$r', 'exerciseId': 'e$r', 'name': 'Exercise $r'},
              ]),
              date: day,
              startedAt: day,
              endedAt: Value(day.add(const Duration(hours: 1))),
              updatedAt: day,
            ),
          );
          for (var r = 0; r < 5; r++) {
            for (var s = 1; s <= 5; s++) {
              b.insert(
                db.sessionSets,
                SessionSetsCompanion.insert(
                  id: '$id-$r-$s',
                  sessionId: id,
                  rowId: 'r$r',
                  exerciseId: 'e$r',
                  setNo: s,
                  kg: 100,
                  reps: const Value(5),
                  loggedAt: day,
                  updatedAt: day,
                ),
              );
            }
          }
        }
        for (var i = 0; i < 730; i++) {
          b.insert(
            db.bodySnapshots,
            BodySnapshotsCompanion.insert(
              date: start.add(Duration(days: i)),
              weightKg: const Value(80),
              updatedAt: start,
            ),
          );
        }
      });
      final watch = Stopwatch()..start();
      // The real isolate: also proves the data can be sent to it.
      final f = await DriftDataExporter(
        db,
        tempDir: () async => tmp,
        now: () => now,
      ).export(onProgress: (_) {}, cancel: ExportCancel());
      watch.stop();
      expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
      final zip = ZipDecoder().decodeBytes(File(f.path).readAsBytesSync());
      final sets = utf8.decode(zip.findFile('sets.csv')!.content);
      expect('\r\n'.allMatches(sets).length, 416 * 25 + 1);
    });
  });
}

String _date(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';
