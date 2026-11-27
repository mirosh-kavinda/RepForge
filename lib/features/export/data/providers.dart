import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/clock.dart';
import '../../../data/local/database_provider.dart';
import '../domain/data_exporter.dart';
import 'drift_data_exporter.dart';
import 'share_plus_export_share.dart';

part 'providers.g.dart';

@riverpod
DataExporter dataExporter(Ref ref) => DriftDataExporter(
  ref.watch(appDatabaseProvider),
  tempDir: getTemporaryDirectory,
  now: ref.watch(clockProvider),
);

@riverpod
ExportShare exportShare(Ref ref) => SharePlusExportShare();
