// BOD-02. Phone only; files are named, not paths, so the folder can move.
enum PhotoPose { front, side, back }

class ProgressPhoto {
  const ProgressPhoto({
    required this.id,
    required this.takenAt,
    required this.date,
    required this.pose,
    required this.fileName,
    required this.thumbName,
  });

  final String id;
  final DateTime takenAt;
  // UTC midnight of the phone's calendar day, like body snapshots.
  final DateTime date;
  final PhotoPose pose;
  final String fileName;
  final String thumbName;
}
