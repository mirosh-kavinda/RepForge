import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/logger/presentation/set_kind_sheet.dart';
import 'package:repforge/features/logger/presentation/set_row.dart';

import 'logger_screen_test.dart' show openLogger, sessions, squat;

// The squat row of the Legs template.
const row = 't1';

Finder setRow(int n) => find.byWidgetPredicate(
  (w) => w is SetRow && w.row.id == row && w.setNo == n,
);

Finder inSet(int n, Finder f) => find.descendant(of: setRow(n), matching: f);

Future<void> pick(
  WidgetTester tester,
  SetKind kind, {
  bool failure = false,
}) async {
  await tester.tap(find.byKey(SetKindPicker.kindKey(kind)));
  await tester.pumpAndSettle();
  if (failure) {
    await tester.tap(find.byKey(SetKindPicker.failureKey));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('Save').last);
  await tester.pumpAndSettle();
}

WorkoutSession finishedWithNote(String note) => WorkoutSession(
  id: 'old',
  name: 'Legs',
  templateId: 'legs',
  exercises: [
    SessionExercise(
      id: 'o1',
      exerciseId: 'Barbell_Squat',
      name: 'Barbell Squat',
      note: note,
    ),
  ],
  date: DateTime.utc(2026, 11, 16),
  startedAt: DateTime(2026, 11, 16, 9),
  endedAt: DateTime(2026, 11, 16, 10),
  sets: [squat(1, 100, 5)],
);

void main() {
  group('LOG-04 set types in the logger', () {
    testWidgets('AC1 AC2 a pending set becomes a warm-up, logged as one', (
      tester,
    ) async {
      await openLogger(tester);
      await tester.tap(find.byKey(SetRow.typeKey(row, 1)));
      await tester.pumpAndSettle();
      expect(find.text('Set type'), findsNothing, reason: 'titled by the set');
      await pick(tester, SetKind.warmUp);
      expect(inSet(1, find.text('W1')), findsOneWidget);
      expect(inSet(1, find.text('Warm-up')), findsOneWidget);
      expect(inSet(2, find.text('Set 1')), findsOneWidget);
      await tester.tap(inSet(1, find.text('Log')));
      await tester.pumpAndSettle();
      final s = sessions.active!.sets.single;
      expect((s.kind, s.toFailure), (SetKind.warmUp, false));
    });

    testWidgets('AC1 AC2 long-press a done set: drop, to failure, in words', (
      tester,
    ) async {
      await openLogger(tester);
      await tester.tap(inSet(1, find.text('Log')));
      await tester.pumpAndSettle();
      await tester.longPress(setRow(1));
      await tester.pumpAndSettle();
      await pick(tester, SetKind.drop, failure: true);
      final s = sessions.active!.sets.single;
      expect((s.kind, s.toFailure), (SetKind.drop, true));
      expect(inSet(1, find.text('Drop · Failure')), findsOneWidget);
      expect(inSet(1, find.text('Set 1')), findsOneWidget);
    });

    testWidgets('AC1 the edit sheet changes the type too', (tester) async {
      await openLogger(tester);
      await tester.tap(inSet(1, find.text('Log')));
      await tester.pumpAndSettle();
      await tester.tap(setRow(1));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SetKindPicker.kindKey(SetKind.warmUp)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();
      expect(sessions.active!.sets.single.kind, SetKind.warmUp);
      expect(inSet(1, find.text('W1')), findsOneWidget);
    });

    testWidgets('AC5 last time\'s warm-up comes back as one, as it was', (
      tester,
    ) async {
      await openLogger(
        tester,
        last: {
          'Barbell_Squat': {
            1: squat(1, 60, 5).copyWith(kind: SetKind.warmUp, toFailure: true),
            2: squat(2, 100, 8),
          },
        },
      );
      expect(inSet(1, find.text('W1')), findsOneWidget);
      expect(inSet(1, find.text('Warm-up')), findsOneWidget);
      expect(inSet(1, find.text('Failure')), findsNothing);
      expect(
        inSet(1, find.textContaining('Target: 60 kg × 5')),
        findsOneWidget,
      );
      // The working set was at the top of 5–8: up a step.
      expect(inSet(2, find.text('Set 1')), findsOneWidget);
      expect(
        inSet(2, find.textContaining('Target: 102.5 kg × 5')),
        findsOneWidget,
      );
    });

    testWidgets('AC5 last time\'s extra warm-ups don\'t push sets off', (
      tester,
    ) async {
      await openLogger(
        tester,
        last: {
          'Barbell_Squat': {
            1: squat(1, 40, 5).copyWith(kind: SetKind.warmUp),
            2: squat(2, 60, 5).copyWith(kind: SetKind.warmUp),
            3: squat(3, 100, 6),
            4: squat(4, 100, 6),
          },
        },
      );
      // 2 planned working sets + 2 warm-ups.
      expect(setRow(4), findsOneWidget);
      expect(inSet(3, find.text('Set 1')), findsOneWidget);
      expect(inSet(4, find.text('Set 2')), findsOneWidget);
    });

    testWidgets('AC2 the edit sheet and Log say the shown number', (
      tester,
    ) async {
      await openLogger(tester);
      await tester.tap(find.byKey(SetRow.typeKey(row, 1)));
      await tester.pumpAndSettle();
      await pick(tester, SetKind.warmUp);
      final handle = tester.ensureSemantics();
      expect(find.bySemanticsLabel('Log W1'), findsOneWidget);
      expect(find.bySemanticsLabel('Log set 1'), findsWidgets);
      expect(find.bySemanticsLabel('Log set 2'), findsNothing);
      handle.dispose();
      await tester.tap(inSet(1, find.text('Log')));
      await tester.pumpAndSettle();
      await tester.tap(setRow(1));
      await tester.pumpAndSettle();
      expect(find.text('Barbell Squat · Edit W1'), findsOneWidget);
    });

    testWidgets('edge a logged warm-up does not pre-fill the working set', (
      tester,
    ) async {
      await openLogger(tester);
      await tester.tap(find.byKey(SetRow.typeKey(row, 1)));
      await tester.pumpAndSettle();
      await pick(tester, SetKind.warmUp);
      // Log the warm-up at 102.5 kg: one step up from the 100 kg target.
      await tester.tap(inSet(1, find.byIcon(Icons.add)).first);
      await tester.pumpAndSettle();
      await tester.tap(inSet(1, find.text('Log')));
      await tester.pumpAndSettle();
      expect(sessions.active!.sets.single.kg, 102.5);
      expect(inSet(2, find.textContaining('100')), findsWidgets);
      expect(inSet(2, find.textContaining('102.5')), findsNothing);
    });

    testWidgets('NFR-06 the type button is 48 dp and labelled; 200 % fits', (
      tester,
    ) async {
      await openLogger(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      final size = tester.getSize(find.byKey(SetRow.typeKey(row, 1)));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(find.byTooltip('Set type for Set 1'), findsWidgets);
    });
  });

  group('LOG-04 exercise notes', () {
    Future<void> writeNote(WidgetTester tester, String text) async {
      await tester.tap(find.text('Add note').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, text);
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();
    }

    testWidgets('AC6 a note is saved with the workout; empty removes it', (
      tester,
    ) async {
      await openLogger(tester);
      await writeNote(tester, '  Elbows in  ');
      expect(sessions.active!.exercises.first.note, 'Elbows in');
      expect(find.text('Elbows in'), findsOneWidget);
      await tester.tap(find.text('Edit note'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, ' ');
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();
      expect(sessions.active!.exercises.first.note, isNull);
      expect(find.text('Edit note'), findsNothing);
    });

    testWidgets('AC7 last time\'s note shows until I write one', (
      tester,
    ) async {
      await openLogger(tester, start: false);
      sessions.finishedList.add(finishedWithNote('Use the wide stance'));
      await tester.tap(find.text('Start workout'));
      await tester.pumpAndSettle();
      expect(find.text('Last time: Use the wide stance'), findsOneWidget);
      await writeNote(tester, 'Felt strong');
      expect(find.textContaining('Last time:'), findsNothing);
      expect(find.text('Felt strong'), findsOneWidget);
    });

    testWidgets('edge a note over 500 characters is cut, with a message', (
      tester,
    ) async {
      await openLogger(tester);
      await writeNote(tester, 'x' * 520);
      expect(sessions.active!.exercises.first.note, hasLength(500));
      expect(
        find.text('Notes are up to 500 characters; the rest was cut.'),
        findsOneWidget,
      );
    });
  });
}
