class ExportCancelled implements Exception {
  const ExportCancelled();
}

// AC10: leaving the screen cancels a running export.
class ExportCancel {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;

  void check() {
    if (_cancelled) throw const ExportCancelled();
  }
}

typedef ExportFile = ({String path, String name});

// SYN-03: makes the zip on the phone; no network, no account needed (AC9).
abstract interface class DataExporter {
  // [onProgress] gets 0..1. Throws [ExportCancelled] once cancelled; either
  // way no partial file is left.
  Future<ExportFile> export({
    required void Function(double done) onProgress,
    required ExportCancel cancel,
  });

  // AC11: the temporary file goes once the share sheet closes.
  Future<void> discard(ExportFile file);
}

enum ShareOutcome { shared, dismissed }

abstract interface class ExportShare {
  // Completes when the share sheet closes.
  Future<ShareOutcome> share(ExportFile file);
}
