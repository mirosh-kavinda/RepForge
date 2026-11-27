import 'package:share_plus/share_plus.dart';

import '../domain/data_exporter.dart';

class SharePlusExportShare implements ExportShare {
  @override
  Future<ShareOutcome> share(ExportFile file) async {
    final r = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/zip', name: file.name)],
        fileNameOverrides: [file.name],
      ),
    );
    // Some Android targets report "unavailable": it may well have been
    // shared, so only a clear dismiss says otherwise (plan: risks).
    return r.status == ShareResultStatus.dismissed
        ? ShareOutcome.dismissed
        : ShareOutcome.shared;
  }
}
