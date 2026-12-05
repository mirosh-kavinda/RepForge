import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/features/auth/domain/auth_user.dart';
import 'package:repforge/features/export/data/providers.dart';
import 'package:repforge/features/export/domain/data_exporter.dart';
import 'package:repforge/features/export/presentation/export_screen.dart';
import 'package:repforge/features/settings/presentation/profile_screen.dart';

import '../../auth/fake_auth_repository.dart';
import '../../settings/settings_app.dart';

const file = (path: '/tmp/x.zip', name: 'repforge-export-2026-11-24.zip');

class FakeExporter implements DataExporter {
  Completer<ExportFile>? gate;
  Object? error;
  var runs = 0;
  ExportCancel? cancel;
  final discarded = <ExportFile>[];

  @override
  Future<ExportFile> export({
    required void Function(double done) onProgress,
    required ExportCancel cancel,
  }) async {
    runs++;
    this.cancel = cancel;
    onProgress(0.47);
    if (gate case final g?) return g.future;
    if (error case final e?) throw e;
    return file;
  }

  @override
  Future<void> discard(ExportFile f) async => discarded.add(f);
}

class FakeShare implements ExportShare {
  ShareOutcome outcome = ShareOutcome.shared;
  Object? error;
  final shared = <ExportFile>[];

  @override
  Future<ShareOutcome> share(ExportFile f) async {
    shared.add(f);
    if (error case final e?) throw e;
    return outcome;
  }
}

late FakeExporter exporter;
late FakeShare share;

Future<void> openExport(
  WidgetTester tester, {
  FakeExporter? ex,
  FakeShare? sh,
  AuthUser? user,
  double textScale = 1,
  bool settle = true,
}) async {
  exporter = ex ?? FakeExporter();
  share = sh ?? FakeShare();
  await pumpProfile(
    tester,
    textScale: textScale,
    auth: user == null ? null : FakeAuthRepository(user: user),
    extra: [
      dataExporterProvider.overrideWithValue(exporter),
      exportShareProvider.overrideWithValue(share),
    ],
  );
  await scrollTo(tester, find.byKey(ProfileScreen.exportKey));
  await tester.ensureVisible(find.byKey(ProfileScreen.exportKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ProfileScreen.exportKey));
  settle ? await tester.pumpAndSettle() : await tester.pump();
}

void main() {
  group('SYN-03 export screen', () {
    testWidgets('AC1 the settings row says what it holds', (tester) async {
      await pumpProfile(tester);
      await scrollTo(tester, find.byKey(ProfileScreen.exportKey));
      expect(find.text('Export my data'), findsOneWidget);
      expect(
        find.text('Workouts, body and goals as CSV and JSON'),
        findsOneWidget,
      );
    });

    testWidgets('AC1 Export my data makes the zip and opens the share sheet; '
        'AC11 the temporary file is removed', (tester) async {
      await openExport(tester);
      expect(exporter.runs, 1);
      expect(share.shared, [file]);
      expect(exporter.discarded, [file]);
      expect(find.text('Export shared'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.byKey(ExportScreen.againKey), findsNothing);
    });

    testWidgets('AC11 a dismissed share sheet: not shared, nothing lost, '
        'try again', (tester) async {
      await openExport(
        tester,
        sh: FakeShare()..outcome = ShareOutcome.dismissed,
      );
      expect(find.text('Export not shared. Nothing was lost.'), findsOneWidget);
      expect(exporter.discarded, [file]);
      await tester.tap(find.byKey(ExportScreen.againKey));
      await tester.pumpAndSettle();
      expect(exporter.runs, 2);
      expect(share.shared, hasLength(2));
    });

    testWidgets('AC11 sharing that fails reads as not shared', (tester) async {
      await openExport(tester, sh: FakeShare()..error = Exception('boom'));
      expect(find.text('Export not shared. Nothing was lost.'), findsOneWidget);
      expect(exporter.discarded, [file]);
    });

    testWidgets('edge low storage: a message and try again', (tester) async {
      await openExport(
        tester,
        ex: FakeExporter()..error = Exception('No space left on device'),
      );
      expect(
        find.text(
          "Couldn't make the export. Check free space on your phone and "
          'try again.',
        ),
        findsOneWidget,
      );
      expect(share.shared, isEmpty);
      expect(find.byKey(ExportScreen.againKey), findsOneWidget);
    });

    testWidgets('AC10 progress is shown and announced; leaving cancels', (
      tester,
    ) async {
      final gate = Completer<ExportFile>();
      await openExport(tester, ex: FakeExporter()..gate = gate, settle: false);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Preparing your export: 40\u00a0%'), findsOneWidget);
      final handle = tester.ensureSemantics();
      final bar = tester.getSemantics(find.byType(LinearProgressIndicator));
      expect(bar.label, 'Export my data');
      expect(bar.value, '47');
      handle.dispose();
      expect(find.text('Cancel'), findsOneWidget);
      await tester.tap(find.byKey(ExportScreen.doneKey));
      await tester.pumpAndSettle();
      expect(exporter.cancel!.isCancelled, isTrue);
      expect(find.byType(ExportScreen), findsNothing);
      // The file made after all is never shared, and is removed.
      gate.complete(file);
      await tester.pumpAndSettle();
      expect(share.shared, isEmpty);
      expect(exporter.discarded, [file]);
    });

    testWidgets('AC9 a guest exports the same way', (tester) async {
      await openExport(tester, user: AuthUser.localGuest(id: 'g1'));
      expect(share.shared, [file]);
      expect(find.text('Export shared'), findsOneWidget);
    });

    testWidgets('NFR-06 200 % text fits; buttons are 48 dp', (tester) async {
      await openExport(
        tester,
        sh: FakeShare()..outcome = ShareOutcome.dismissed,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      for (final k in [ExportScreen.againKey, ExportScreen.doneKey]) {
        await tester.scrollUntilVisible(
          find.byKey(k),
          100,
          scrollable: find
              .descendant(
                of: find.byType(ExportScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(tester.getSize(find.byKey(k)).height, greaterThanOrEqualTo(48));
      }
    });
  });
}
