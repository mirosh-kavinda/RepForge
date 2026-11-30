import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/features/body/domain/body_snapshot.dart';
import 'package:repforge/features/body/domain/photo_rules.dart';
import 'package:repforge/features/body/domain/progress_photo.dart';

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

BodySnapshot snap(DateTime day, double kg) =>
    BodySnapshot(id: 's$day', date: day, weightKg: kg);

bool all(ProgressPhoto _) => true;

void main() {
  final d1 = DateTime.utc(2026, 9, 28);
  final d2 = DateTime.utc(2026, 10, 24);
  final d3 = DateTime.utc(2026, 11, 21);
  final photos = [
    photo('a', d1),
    photo('b', d2),
    photo('c', d3),
    photo('side', d3, pose: PhotoPose.side),
  ];

  group('BOD-02 AC3 ghost', () {
    test('latest photo in the pose', () {
      expect(ghostFor(PhotoPose.front, photos, all)?.id, 'c');
      expect(ghostFor(PhotoPose.side, photos, all)?.id, 'side');
    });

    test('none in the pose gives no ghost', () {
      expect(ghostFor(PhotoPose.back, photos, all), isNull);
    });

    test('edge: a photo whose file is missing is never the ghost', () {
      expect(ghostFor(PhotoPose.front, photos, (p) => p.id != 'c')?.id, 'b');
    });
  });

  group('BOD-02 AC6 AC7 pair', () {
    test('default is first and latest, oldest left', () {
      final pair = defaultPair(PhotoPose.front, photos, all)!;
      expect(pair.left.id, 'a');
      expect(pair.right?.id, 'c');
    });

    test('one photo shows alone', () {
      final pair = defaultPair(PhotoPose.side, photos, all)!;
      expect(pair.left.id, 'side');
      expect(pair.right, isNull);
    });

    test('no photo gives no pair', () {
      expect(defaultPair(PhotoPose.back, photos, all), isNull);
    });

    test('order puts the older on the left whichever side changed', () {
      final pair = orderPair(photos[2], photos[1]);
      expect(pair.left.id, 'b');
      expect(pair.right?.id, 'c');
    });

    test('the same photo on both sides collapses to one', () {
      expect(orderPair(photos[0], photos[0]).right, isNull);
    });

    test('photos of one day keep the time order', () {
      final early = photo('e', d3);
      final late = ProgressPhoto(
        id: 'l',
        takenAt: d3.add(const Duration(hours: 20)),
        date: d3,
        pose: PhotoPose.front,
        fileName: 'l.jpg',
        thumbName: 'l_t.jpg',
      );
      expect(orderPair(late, early).left.id, 'e');
    });
  });

  group('BOD-02 AC8 stats', () {
    test('nearest snapshot within 7 days, ties to the earlier', () {
      final snaps = [
        snap(DateTime.utc(2026, 9, 25), 77.4),
        snap(DateTime.utc(2026, 10, 1), 77.0),
        snap(DateTime.utc(2026, 11, 1), 75),
      ];
      expect(nearestSnapshot(d1, snaps)?.weightKg, 77.4);
      expect(nearestSnapshot(d2, snaps), isNull);
    });

    test('weight and body fat for each side; missing side is null', () {
      final snaps = [snap(d1, 77.0), snap(d3, 74.2)];
      final fat = {d1: 17.1, d3: 14.6};
      final s = pairStats(
        defaultPair(PhotoPose.front, photos, all)!,
        snaps,
        (s) => fat[s.date],
      )!;
      expect(s.left.weightKg, 77.0);
      expect(s.right.weightKg, 74.2);
      expect(s.left.bodyFatPct, 17.1);
      expect(s.right.bodyFatPct, 14.6);

      final oneSide = pairStats(defaultPair(PhotoPose.front, photos, all)!, [
        snap(d3, 74.2),
      ], (_) => null)!;
      expect(oneSide.left.weightKg, isNull);
      expect(oneSide.hasWeight, isTrue);
      expect(oneSide.hasFat, isFalse);
    });

    test('hidden when neither side has a snapshot, or one photo', () {
      final pair = defaultPair(PhotoPose.front, photos, all)!;
      expect(pairStats(pair, const [], (_) => null), isNull);
      expect(
        pairStats(defaultPair(PhotoPose.side, photos, all)!, [
          snap(d3, 70),
        ], (_) => null),
        isNull,
      );
    });
  });
}
