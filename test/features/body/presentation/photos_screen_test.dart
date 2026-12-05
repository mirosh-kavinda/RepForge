import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/app.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/core/metrics/units.dart';
import 'package:repforge/features/body/domain/body_snapshot.dart';
import 'package:repforge/features/body/domain/progress_photo.dart';
import 'package:repforge/features/body/presentation/body_card.dart';
import 'package:repforge/features/body/presentation/photo_view_screen.dart';
import 'package:repforge/features/body/presentation/photos_screen.dart';

import '../../../helpers/app_overrides.dart';
import '../fake_body_repository.dart';
import '../fakes/fake_photo_repository.dart';
import 'body_screens_test.dart' show man, snap;

ProgressPhoto photo(
  String id,
  DateTime day, {
  PhotoPose pose = PhotoPose.front,
}) => ProgressPhoto(
  id: id,
  takenAt: day.add(const Duration(hours: 8)),
  date: day,
  pose: pose,
  fileName: '$id.jpg',
  thumbName: '${id}_t.jpg',
);

final sep28 = DateTime.utc(2026, 9, 28);
final oct24 = DateTime.utc(2026, 10, 24);
final nov21 = DateTime.utc(2026, 11, 21);

late FakePhotoRepository photos;

Future<void> openPhotos(
  WidgetTester tester, {
  List<ProgressPhoto> list = const [],
  List<BodySnapshot> snapshots = const [],
  UnitSystem units = UnitSystem.metric,
  double textScale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  photos = FakePhotoRepository(photos: list);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...signedInOverrides(
          body: FakeBodyRepository(profile: man, snapshots: snapshots),
          photos: photos,
          units: units,
        ),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 24, 8)),
      ],
      child: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: const RepForgeApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Progress'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(BodyCard.photosKey),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(find.byKey(BodyCard.photosKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(BodyCard.photosKey));
  await tester.pumpAndSettle();
}

String label(WidgetTester tester, Key key) =>
    tester.getSemantics(find.byKey(key)).label;

void main() {
  group('BOD-02 progress photos screen', () {
    testWidgets('AC1 AC10 empty state with Add photo and the privacy line', (
      tester,
    ) async {
      await openPhotos(tester);
      expect(find.text('No progress photos yet'), findsOneWidget);
      expect(find.byKey(PhotosScreen.addKey), findsOneWidget);
      expect(
        find.text('Private to you. Kept on this phone only.'),
        findsOneWidget,
      );
    });

    testWidgets('AC6 first and latest of the pose, oldest left; grid newest '
        'first', (tester) async {
      await openPhotos(
        tester,
        list: [photo('a', sep28), photo('b', oct24), photo('c', nov21)],
      );
      expect(
        label(tester, PhotosScreen.leftKey),
        'Earlier photo: Front photo, September 28',
      );
      expect(
        label(tester, PhotosScreen.rightKey),
        'Later photo: Front photo, November 21',
      );
      expect(find.text('ALL PHOTOS · FRONT'), findsOneWidget);
      final xs = [
        for (final id in ['c', 'b', 'a'])
          tester.getTopLeft(find.byKey(PhotosScreen.thumbKey(id))).dx,
      ];
      expect(xs, orderedEquals([...xs]..sort()));
    });

    testWidgets('AC6 the pose choice filters', (tester) async {
      await openPhotos(
        tester,
        list: [
          photo('a', sep28),
          photo('s', oct24, pose: PhotoPose.side),
        ],
      );
      await tester.tap(find.text('Side'));
      await tester.pumpAndSettle();
      expect(find.byKey(PhotosScreen.thumbKey('s')), findsOneWidget);
      expect(find.byKey(PhotosScreen.thumbKey('a')), findsNothing);
      expect(find.text('Add another to compare'), findsOneWidget);

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('No progress photos yet'), findsOneWidget);
    });

    testWidgets('AC7 select a side, tap a thumbnail; older stays left', (
      tester,
    ) async {
      await openPhotos(
        tester,
        list: [photo('a', sep28), photo('b', oct24), photo('c', nov21)],
      );
      await tester.tap(find.byKey(PhotosScreen.rightKey));
      await tester.pumpAndSettle();
      expect(find.text('Selected'), findsOneWidget);

      await tester.ensureVisible(find.byKey(PhotosScreen.thumbKey('b')));
      await tester.tap(find.byKey(PhotosScreen.thumbKey('b')));
      await tester.pumpAndSettle();
      expect(find.text('Selected'), findsNothing);
      expect(label(tester, PhotosScreen.rightKey), contains('October 24'));

      // Replacing the left with a newer one swaps them.
      await tester.ensureVisible(find.byKey(PhotosScreen.leftKey));
      await tester.tap(find.byKey(PhotosScreen.leftKey));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(PhotosScreen.thumbKey('c')));
      await tester.tap(find.byKey(PhotosScreen.thumbKey('c')));
      await tester.pumpAndSettle();
      expect(label(tester, PhotosScreen.leftKey), contains('October 24'));
      expect(label(tester, PhotosScreen.rightKey), contains('November 21'));
    });

    testWidgets('AC7 picking the photo already on the other side keeps two', (
      tester,
    ) async {
      await openPhotos(
        tester,
        list: [photo('a', sep28), photo('b', oct24), photo('c', nov21)],
      );
      await tester.tap(find.byKey(PhotosScreen.leftKey));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(PhotosScreen.thumbKey('c')));
      await tester.tap(find.byKey(PhotosScreen.thumbKey('c')));
      await tester.pumpAndSettle();
      expect(find.text('Add another to compare'), findsNothing);
      expect(find.text('Selected'), findsNothing);
      expect(label(tester, PhotosScreen.leftKey), contains('September 28'));
      expect(label(tester, PhotosScreen.rightKey), contains('November 21'));
    });

    testWidgets('AC8 weight and body fat from the nearest snapshots', (
      tester,
    ) async {
      await openPhotos(
        tester,
        list: [photo('a', sep28), photo('c', nov21)],
        snapshots: [
          snap('s1', DateTime.utc(2026, 9, 30), 77.0, scale: 17.1),
          snap('s2', DateTime.utc(2026, 11, 20), 74.2, scale: 14.6),
        ],
      );
      expect(find.text('Weight 77.0 kg → 74.2 kg'), findsOneWidget);
      expect(find.text('Body fat 17.1\u00a0% → 14.6\u00a0%'), findsOneWidget);
    });

    testWidgets('AC8 a side without a snapshot shows a dash; units follow', (
      tester,
    ) async {
      await openPhotos(
        tester,
        list: [photo('a', sep28), photo('c', nov21)],
        snapshots: [snap('s2', nov21, 74.2)],
        units: UnitSystem.imperial,
      );
      expect(find.text('Weight — → 163.6 lb'), findsOneWidget);
    });

    testWidgets('AC8 the line is hidden with no snapshot in range', (
      tester,
    ) async {
      await openPhotos(
        tester,
        list: [photo('a', sep28), photo('c', nov21)],
        snapshots: [snap('s', DateTime.utc(2026, 10, 20), 75)],
      );
      expect(find.byKey(PhotosScreen.statsKey), findsNothing);
    });

    testWidgets('edge: a missing file shows a placeholder and is not paired', (
      tester,
    ) async {
      await openPhotos(
        tester,
        list: [photo('a', sep28), photo('b', oct24), photo('c', nov21)],
      );
      photos.files.files.remove('c_t.jpg');
      await tester.tap(find.text('Side'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Front'));
      await tester.pumpAndSettle();
      expect(find.text('Photo file missing'), findsWidgets);
      expect(label(tester, PhotosScreen.rightKey), contains('October 24'));
    });

    testWidgets('edge: a photo with a missing thumbnail opens and deletes', (
      tester,
    ) async {
      await openPhotos(tester, list: [photo('a', sep28), photo('c', nov21)]);
      photos.files.files.remove('a_t.jpg');
      await tester.tap(find.text('Side'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Front'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(PhotosScreen.thumbKey('a')));
      await tester.tap(find.byKey(PhotosScreen.thumbKey('a')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(PhotoViewScreen.deleteKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(PhotoViewScreen.confirmKey));
      await tester.pumpAndSettle();
      expect(photos.photos.map((p) => p.id), ['c']);
      expect(find.text('Photo file missing'), findsNothing);
    });

    testWidgets('AC9 open a photo, Delete confirms and removes it', (
      tester,
    ) async {
      await openPhotos(tester, list: [photo('a', sep28), photo('c', nov21)]);
      await tester.ensureVisible(find.byKey(PhotosScreen.thumbKey('c')));
      await tester.tap(find.byKey(PhotosScreen.thumbKey('c')));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoViewScreen), findsOneWidget);
      expect(find.text('Front · Nov 21'), findsOneWidget);

      await tester.tap(find.byKey(PhotoViewScreen.deleteKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(photos.photos, hasLength(2));

      await tester.tap(find.byKey(PhotoViewScreen.deleteKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(PhotoViewScreen.confirmKey));
      await tester.pumpAndSettle();
      expect(find.byType(PhotosScreen), findsOneWidget);
      expect(photos.photos.map((p) => p.id), ['a']);
      expect(photos.files.exists('c.jpg'), isFalse);
      expect(find.byKey(PhotosScreen.thumbKey('c')), findsNothing);
    });

    testWidgets('NFR-06 at 200 % text: no overflow, 48 dp targets, labels', (
      tester,
    ) async {
      await openPhotos(
        tester,
        list: [photo('a', sep28), photo('b', oct24), photo('c', nov21)],
        snapshots: [snap('s1', sep28, 77.0), snap('s2', nov21, 74.2)],
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      for (final key in [PhotosScreen.leftKey, PhotosScreen.thumbKey('a')]) {
        await tester.scrollUntilVisible(
          find.byKey(key),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        final size = tester.getSize(find.byKey(key));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
      expect(
        label(tester, PhotosScreen.thumbKey('a')),
        'Front photo, September 28',
      );
    });
  });
}
