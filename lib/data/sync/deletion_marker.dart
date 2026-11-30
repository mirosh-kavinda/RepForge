import '../local/app_database.dart';

// erasing: the cloud copy is being deleted; erased: it's gone; leaving: the
// sign-in is being deleted, so finding none means it went.
enum DeletionStage { erasing, erased, leaving }

typedef PendingDeletion = ({DeletionStage stage, String uid});

// DEL-01: a deletion that started and hasn't finished. In app_meta, so the
// wipe that ends the deletion removes it too.
class DeletionMarker {
  DeletionMarker(this._db);

  final AppDatabase _db;

  static const key = 'account.deletion';

  static PendingDeletion? _parse(String? v) {
    final bar = v?.indexOf('|') ?? -1;
    if (bar < 0) return null;
    final stage = DeletionStage.values.asNameMap()[v!.substring(0, bar)];
    return stage == null ? null : (stage: stage, uid: v.substring(bar + 1));
  }

  Future<PendingDeletion?> read() async => _parse(await _db.readMeta(key));

  Stream<PendingDeletion?> watch() => _db.watchMeta(key).map(_parse).distinct();

  Future<void> write(DeletionStage stage, String uid) =>
      _db.writeMeta(key, '${stage.name}|$uid');
}
