import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/core/metrics/projection.dart';
import 'package:repforge/core/metrics/units.dart';
import 'package:repforge/features/goals/domain/goal_check_in.dart';
import 'package:repforge/features/goals/domain/goal_rules.dart';
import 'package:repforge/features/goals/presentation/drift_badge.dart';
import 'package:repforge/features/goals/presentation/goal_card.dart';
import 'package:repforge/features/goals/presentation/goal_check_ins_screen.dart';
import 'package:repforge/features/goals/presentation/goal_form_screen.dart';

import '../goal_app.dart';
import 'goals_screen_test.dart' show menu;

GoalCheckIn ci(
  DateTime week,
  double? value,
  Projection projection, {
  Pace? pace,
}) => GoalCheckIn(
  id: 'c-$week',
  goalId: 'a',
  week: week,
  value: value,
  projection: projection,
  pace: pace,
  createdAt: week.add(const Duration(days: 7, hours: 8)),
);

// Projected Dec 1 a fortnight ago, Dec 29 last week: 4 weeks later.
final drifted = [
  ci(d(9), 83, OnTrack(d(1, 12)), pace: Pace.onPace),
  ci(d(16), 82.6, OnTrack(d(29, 12))),
];

void main() {
  group('GOL-02 goals screen', () {
    testWidgets('AC3 AC5 change since last check-in, Drifting with why', (
      tester,
    ) async {
      await pumpApp(
        tester,
        body: falling,
        initial: [weightGoal('a')],
        initialCheckIns: drifted,
      );
      await openGoals(tester);
      expect(find.text('−0.6 kg since last check-in'), findsOneWidget);
      expect(find.text('Drifting'), findsOneWidget);
      expect(
        find.text('Projected 4 weeks later than last week'),
        findsOneWidget,
      );
      expect(find.text('Adjust deadline'), findsOneWidget);
      expect(find.text('Edit target'), findsOneWidget);
    });

    testWidgets('AC3 no change; no line before the first check-in', (
      tester,
    ) async {
      await pumpApp(
        tester,
        body: falling,
        initial: [weightGoal('a'), weightGoal('b', day: 2)],
        initialCheckIns: [ci(d(16), 82.02, const NotEnoughData())],
      );
      await openGoals(tester);
      expect(find.text('No change'), findsOneWidget);
      expect(find.text('Drifting'), findsNothing);
    });

    testWidgets('AC3 shown in my unit', (tester) async {
      await pumpApp(
        tester,
        body: falling,
        units: UnitSystem.imperial,
        initial: [weightGoal('a')],
        initialCheckIns: [ci(d(16), 81, const NotEnoughData())],
      );
      await openGoals(tester);
      expect(find.text('+2.2 lb since last check-in'), findsOneWidget);
    });

    testWidgets('AC5 Adjust deadline opens the editor on its date picker', (
      tester,
    ) async {
      await pumpApp(
        tester,
        body: falling,
        initial: [weightGoal('a')],
        initialCheckIns: drifted,
      );
      await openGoals(tester);
      await tester.tap(find.byKey(DriftBadge.deadlineKey('a')));
      await tester.pumpAndSettle();
      expect(find.byType(GoalFormScreen), findsOneWidget);
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });

    testWidgets(
      'AC5 AC8 Edit target focuses it; the badge stays after a save',
      (tester) async {
        await pumpApp(
          tester,
          body: falling,
          initial: [weightGoal('a')],
          initialCheckIns: drifted,
        );
        await openGoals(tester);
        await tester.tap(find.byKey(DriftBadge.targetKey('a')));
        await tester.pumpAndSettle();
        final field = tester.widget<TextField>(
          find.byKey(GoalFormScreen.targetKey),
        );
        expect(field.focusNode?.hasFocus ?? field.autofocus, isTrue);
        // The live projection is on the form.
        expect(find.textContaining('Projected'), findsWidgets);
        await tester.enterText(find.byKey(GoalFormScreen.targetKey), '81');
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(GoalFormScreen.saveKey));
        await tester.pumpAndSettle();
        expect(goals.byId('a')!.target, 81);
        expect(find.text('Drifting'), findsOneWidget);
        // AC8: the row's projection moved at once (81 kg lands sooner).
        expect(find.text('84.0 kg → 82.0 kg → 81.0 kg'), findsOneWidget);
      },
    );

    testWidgets('AC9 an achieved goal shows no badge', (tester) async {
      await pumpApp(
        tester,
        body: falling,
        initial: [weightGoal('a').copyWith(achievedAt: d(20))],
        initialCheckIns: drifted,
      );
      await openGoals(tester);
      expect(find.text('Drifting'), findsNothing);
    });

    testWidgets('AC2 Check-ins: newest first, in words', (tester) async {
      await pumpApp(
        tester,
        body: falling,
        initial: [weightGoal('a', deadline: d(1, 1, 2027))],
        initialCheckIns: [...drifted, ci(d(2), null, const NotEnoughData())],
      );
      await openGoals(tester);
      await menu(tester, 'a', 'Check-ins');
      expect(find.byType(GoalCheckInsScreen), findsOneWidget);
      final rows = [
        for (final w in [d(16), d(9), d(2)])
          tester.getTopLeft(find.byKey(GoalCheckInsScreen.rowKey(w))).dy,
      ];
      expect(rows, orderedEquals([...rows]..sort()));
      expect(find.text('Week of Nov 16, 2026'), findsOneWidget);
      expect(find.text('82.6 kg'), findsOneWidget);
      expect(find.text('Projected: Dec 29, 2026'), findsOneWidget);
      expect(find.text('Projected: Dec 1, 2026 · On pace'), findsOneWidget);
      expect(find.text('No data yet'), findsOneWidget);
      expect(find.textContaining('Not enough data yet'), findsOneWidget);
    });

    testWidgets('AC2 none yet says when the first comes', (tester) async {
      await pumpApp(tester, body: falling, initial: [weightGoal('a')]);
      await openGoals(tester);
      await menu(tester, 'a', 'Check-ins');
      expect(
        find.text('No check-ins yet. Goals are checked every Monday.'),
        findsOneWidget,
      );
    });

    testWidgets('NFR-06 200 % text fits; actions are 48 dp and labelled', (
      tester,
    ) async {
      await pumpApp(
        tester,
        body: falling,
        initial: [weightGoal('a')],
        initialCheckIns: drifted,
        textScale: 2,
      );
      await openGoals(tester);
      expect(tester.takeException(), isNull);
      for (final k in [
        DriftBadge.deadlineKey('a'),
        DriftBadge.targetKey('a'),
      ]) {
        final size = tester.getSize(find.byKey(k));
        expect(size.height, greaterThanOrEqualTo(48));
        expect(size.width, greaterThanOrEqualTo(48));
      }
      final handle = tester.ensureSemantics();
      expect(
        find.bySemanticsLabel(
          RegExp('Drifting.*later than last week', dotAll: true),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('GOL-02 check-ins NFR-06', () {
    testWidgets('200 % text fits; one label per check-in', (tester) async {
      await pumpApp(
        tester,
        body: falling,
        initial: [weightGoal('a', deadline: d(1, 1, 2027))],
        initialCheckIns: drifted,
        textScale: 2,
      );
      await openGoals(tester);
      await menu(tester, 'a', 'Check-ins');
      expect(tester.takeException(), isNull);
      final handle = tester.ensureSemantics();
      expect(
        find.bySemanticsLabel(
          RegExp('Week of Nov 9, 2026.*83.0 kg.*On pace', dotAll: true),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('GOL-02 Home goal card', () {
    testWidgets('AC5 the Home card shows the badge and both actions', (
      tester,
    ) async {
      await pumpApp(
        tester,
        body: falling,
        initial: [weightGoal('a')],
        initialCheckIns: drifted,
      );
      expect(find.byKey(GoalCard.cardKey), findsOneWidget);
      expect(find.text('Drifting'), findsOneWidget);
      await tester.tap(find.byKey(DriftBadge.deadlineKey('a')));
      await tester.pumpAndSettle();
      expect(find.byType(GoalFormScreen), findsOneWidget);
    });
  });
}
