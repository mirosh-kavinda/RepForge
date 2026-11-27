# SYN-03: tasks

Plan: ./plan.md · One commit `SYN-03: …` after T6 (no per-task commits).

- [x] T1 `csv.dart`: quoting, BOM, CRLF, ISO dates / instants, dot decimals, injection guard — test: `test/features/export/domain/csv_test.dart` (AC6)
- [x] T2 `ExportData` + `exportFiles`: every CSV with headers, imperial lb / in columns, JSON with version, ids and updatedAt — test: `test/features/export/domain/export_files_test.dart` (AC2–AC5, AC8) (parallel with T1)
- [x] T3 `DriftExportReader`: live rows, finished workouts, exercise names incl. deleted customs, units from profile — test: `test/features/export/data/drift_export_reader_test.dart` (AC7, edge)
- [x] T4 `DriftDataExporter` (isolate build, zip, temp file, cancel, cleanup) + `SharePlusExportShare`, providers, `archive` direct — test: `test/features/export/data/drift_data_exporter_test.dart` (AC1, AC10, AC11, edges)
- [x] T5 Export screen, settings row, route, strings, docs/architecture.md — test: `test/features/export/presentation/export_screen_test.dart`, settings row case (AC1, AC9–AC11, NFR-06)
- [x] T6 Run spec-reviewer against spec.md; fix gaps (check-ins / day records of deleted goals and cycles, cycle with no days, exerciseNames in JSON, progress announced in 10 % steps, visible BOM escape); set SYN-03 Done
