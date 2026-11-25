import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/data/local/app_database.dart';
import 'package:repforge/features/body/data/drift_photo_repository.dart';
import 'package:repforge/features/body/domain/photo_files.dart';
import 'package:repforge/features/body/domain/progress_photo.dart';

import '../fakes/fake_photo_files.dart';

void main() {
  late AppDatabase db;
  late FakePhotoFiles files;
  late DriftPhotoRepository repo;
  var now = DateTime(2026, 11, 21, 7, 30);
  final bytes = Uint8List.fromList([1, 2, 3]);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    files = FakePhotoFiles();
    repo = DriftPhotoRepository(db, files, now: () => now);
  });
  tearDown(() => db.close());

  Future<int> outbox() async =>
      (await db.customSelect('SELECT count(*) AS c FROM outbox').getSingle())
          .read<int>('c');

  group('BOD-02 photo repository', () {
    test(
      'AC4 stores today in the pose, files and row; never in the outbox',
      () async {
        final p = await repo.add(PhotoPose.side, bytes);

        expect(p.date, DateTime.utc(2026, 11, 21));
        expect(p.pose, PhotoPose.side);
        expect(files.exists(p.fileName), isTrue);
        expect(files.exists(p.thumbName), isTrue);
        final all = await repo.watchAll().first;
        expect(all.single.id, p.id);
        expect(await outbox(), 0);
      },
    );

    test('AC2 the last pose saved is the next default; front first', () async {
      expect(await repo.lastPose(), PhotoPose.front);
      await repo.add(PhotoPose.back, bytes);
      expect(await repo.lastPose(), PhotoPose.back);
    });

    test(
      'AC4 several photos of one pose on one day are all kept, newest first',
      () async {
        final a = await repo.add(PhotoPose.front, bytes);
        now = now.add(const Duration(minutes: 1));
        final b = await repo.add(PhotoPose.front, bytes);
        expect((await repo.watchAll().first).map((p) => p.id), [b.id, a.id]);
      },
    );

    test('AC9 delete hides the row and removes both files', () async {
      final p = await repo.add(PhotoPose.front, bytes);
      await repo.delete(p);
      expect(await repo.watchAll().first, isEmpty);
      expect(files.files, isEmpty);
      expect(await outbox(), 0);
    });

    test('edge: no space writes no row', () async {
      files.failNextWrite = const NoSpaceFailure();
      await expectLater(
        repo.add(PhotoPose.front, bytes),
        throwsA(isA<NoSpaceFailure>()),
      );
      expect(await repo.watchAll().first, isEmpty);
    });

    test('edge: a failed row insert removes the files it wrote', () async {
      await db.customStatement('DROP TABLE progress_photos');
      await expectLater(repo.add(PhotoPose.front, bytes), throwsA(anything));
      expect(files.files, isEmpty);
    });

    test('edge: rows whose photo file is gone are hidden; a missing '
        'thumbnail alone is kept', () async {
      final a = await repo.add(PhotoPose.front, bytes);
      now = now.add(const Duration(minutes: 1));
      final b = await repo.add(PhotoPose.front, bytes);
      files.files
        ..remove(a.fileName)
        ..remove(b.thumbName);
      expect(await repo.pruneMissing(), 1);
      expect((await repo.watchAll().first).map((p) => p.id), [b.id]);
      expect(await repo.pruneMissing(), 0);
    });

    test('edge: a database that is full reports no space', () async {
      await db.customStatement(
        'CREATE TRIGGER full BEFORE INSERT ON progress_photos '
        "BEGIN SELECT RAISE(ABORT, 'database or disk is full'); END",
      );
      await expectLater(
        repo.add(PhotoPose.front, bytes),
        throwsA(isA<NoSpaceFailure>()),
      );
      expect(files.files, isEmpty);
    });

    test('AC3 ghost overlay is on by default and remembered', () async {
      expect(await repo.watchGhostOn().first, isTrue);
      await repo.setGhostOn(false);
      expect(await repo.watchGhostOn().first, isFalse);
    });
  });
}
