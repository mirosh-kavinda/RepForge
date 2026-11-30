import 'body_snapshot.dart';
import 'progress_photo.dart';

List<ProgressPhoto> ofPose(List<ProgressPhoto> photos, PhotoPose pose) => [
  for (final p in photos)
    if (p.pose == pose) p,
]..sort((a, b) => b.takenAt.compareTo(a.takenAt));

// AC3, edge: the latest photo in the pose whose file is still there.
ProgressPhoto? ghostFor(
  PhotoPose pose,
  List<ProgressPhoto> photos,
  bool Function(ProgressPhoto) fileExists,
) {
  for (final p in ofPose(photos, pose)) {
    if (fileExists(p)) return p;
  }
  return null;
}

class PhotoPair {
  const PhotoPair(this.left, this.right);

  final ProgressPhoto left;
  // Null with one photo in the pose (AC7: "Add another to compare").
  final ProgressPhoto? right;
}

// AC7: the older one always on the left.
PhotoPair orderPair(ProgressPhoto a, ProgressPhoto? b) {
  if (b == null || b.id == a.id) return PhotoPair(a, null);
  return a.takenAt.isAfter(b.takenAt) ? PhotoPair(b, a) : PhotoPair(a, b);
}

// AC6: first and latest of the pose; files missing are skipped (edge).
PhotoPair? defaultPair(
  PhotoPose pose,
  List<ProgressPhoto> photos,
  bool Function(ProgressPhoto) fileExists,
) {
  final usable = [
    for (final p in ofPose(photos, pose))
      if (fileExists(p)) p,
  ];
  if (usable.isEmpty) return null;
  return orderPair(usable.last, usable.length > 1 ? usable.first : null);
}

const nearestSnapshotDays = 7;

// AC8: the snapshot closest to the date, within 7 days; ties go to the earlier.
BodySnapshot? nearestSnapshot(DateTime date, List<BodySnapshot> snapshots) {
  BodySnapshot? best;
  int? bestGap;
  for (final s in snapshots) {
    final gap = s.date.difference(date).inDays.abs();
    if (gap > nearestSnapshotDays) continue;
    if (bestGap == null ||
        gap < bestGap ||
        (gap == bestGap && s.date.isBefore(best!.date))) {
      best = s;
      bestGap = gap;
    }
  }
  return best;
}

class SideStats {
  const SideStats({this.weightKg, this.bodyFatPct});

  final double? weightKg;
  final double? bodyFatPct;
}

class PairStats {
  const PairStats(this.left, this.right);

  final SideStats left;
  final SideStats right;

  bool get hasWeight => left.weightKg != null || right.weightKg != null;
  bool get hasFat => left.bodyFatPct != null || right.bodyFatPct != null;
}

// AC8: fatOf gives a snapshot's body fat (saved, or worked out for
// onboarding snapshots, which saved none).
PairStats? pairStats(
  PhotoPair pair,
  List<BodySnapshot> snapshots,
  double? Function(BodySnapshot) fatOf,
) {
  final right = pair.right;
  if (right == null) return null;
  SideStats side(ProgressPhoto p) {
    final s = nearestSnapshot(p.date, snapshots);
    return SideStats(
      weightKg: s?.weightKg,
      bodyFatPct: s == null ? null : fatOf(s),
    );
  }

  final stats = PairStats(side(pair.left), side(right));
  return stats.hasWeight || stats.hasFat ? stats : null;
}
