import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/theme/rf_tokens.dart';
import 'package:repforge/features/library/domain/exercise.dart';
import 'package:repforge/features/progress/domain/muscle_rules.dart';
import 'package:repforge/features/progress/presentation/body_figure.dart';
import 'package:repforge/features/progress/presentation/muscle_section.dart';

import '../../../helpers/contrast.dart';
import '../../../helpers/pump_themed.dart';

// Back 18 (lats 8 + middle back 10), chest 16, legs 14, arms 7.5 → 8,
// shoulders 0, core 0.
const week = <Muscle, double>{
  Muscle.lats: 8,
  Muscle.middleBack: 10,
  Muscle.chest: 16,
  Muscle.quadriceps: 14,
  Muscle.triceps: 7.5,
};

// Groups as the plain sum of their muscles, enough for these widget checks.
MuscleCounts counts(Map<Muscle, double> sets) => (
  muscles: sets,
  groups: {
    for (final g in MuscleGroup.values)
      g: [
        for (final MapEntry(:key, :value) in sets.entries)
          if (groupOf(key) == g) value,
      ].fold(0.0, (a, b) => a + b),
  },
);

Widget section(Map<Muscle, double> sets, {bool tip = false}) => MuscleSection(
  title: 'Sets per muscle',
  emptyText: 'No sets this week',
  sets: counts(sets),
  showTip: tip,
);

String label(WidgetTester tester, Key key) =>
    tester.getSemantics(find.byKey(key)).label;

void main() {
  group('PRG-03 muscle section', () {
    testWidgets('AC4 all six groups, most first, with numbers and under 10', (
      tester,
    ) async {
      await pumpThemed(tester, section(week));
      final ys = [
        for (final g in [
          MuscleGroup.back,
          MuscleGroup.chest,
          MuscleGroup.legs,
          MuscleGroup.arms,
          MuscleGroup.shoulders,
          MuscleGroup.core,
        ])
          tester.getTopLeft(find.byKey(MuscleSection.barKey(g))).dy,
      ];
      expect(ys, orderedEquals([...ys]..sort()));
      expect(
        label(tester, MuscleSection.barKey(MuscleGroup.back)),
        'Back, 18 sets',
      );
      expect(
        label(tester, MuscleSection.barKey(MuscleGroup.arms)),
        'Arms, 8 sets, under 10',
      );
      expect(
        label(tester, MuscleSection.barKey(MuscleGroup.core)),
        'Core, 0 sets, under 10',
      );
      // Three bars, plus the legend's "5 to under 10".
      expect(find.textContaining('under 10'), findsNWidgets(4));
    });

    testWidgets('AC5 figures, legend and one summary for screen readers', (
      tester,
    ) async {
      await pumpThemed(tester, section(week));
      expect(find.byType(BodyFigure), findsNWidgets(2));
      for (final text in ['None', 'Under 5', '5 to under 10', '10+']) {
        expect(find.textContaining(text, findRichText: true), findsOneWidget);
      }
      expect(
        label(tester, MuscleSection.summaryKey),
        'Most trained: Back 18 sets, Chest 16. Not trained: Shoulders, Core.',
      );
    });

    testWidgets('AC6 the tip only when asked for', (tester) async {
      await pumpThemed(tester, section(week, tip: true));
      expect(
        find.textContaining('Arms got 8 sets, under 10. Add 2 sets next week.'),
        findsOneWidget,
      );
      expect(find.textContaining('Focus next week'), findsOneWidget);
      await pumpThemed(tester, section(week));
      expect(find.byKey(MuscleSection.tipKey), findsNothing);
    });

    testWidgets('AC6 every trained group at 10+', (tester) async {
      await pumpThemed(
        tester,
        section(const {Muscle.chest: 10, Muscle.lats: 12}, tip: true),
      );
      expect(
        find.textContaining('Every trained group got 10+ sets.'),
        findsOneWidget,
      );
    });

    testWidgets('AC7 nothing trained: empty text, figures, no tip', (
      tester,
    ) async {
      await pumpThemed(tester, section(const {}, tip: true));
      expect(find.text('No sets this week'), findsOneWidget);
      expect(find.byKey(MuscleSection.barKey(MuscleGroup.chest)), findsNothing);
      expect(find.byType(BodyFigure), findsNWidgets(2));
      expect(find.byKey(MuscleSection.tipKey), findsNothing);
      expect(label(tester, MuscleSection.summaryKey), 'No muscles trained.');
    });

    testWidgets('NFR-06 200 % text in both themes, no overflow', (
      tester,
    ) async {
      for (final b in Brightness.values) {
        await pumpThemed(
          tester,
          section(week, tip: true),
          brightness: b,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        // The bar goes under the name, not beside it.
        final row = find.byKey(MuscleSection.barKey(MuscleGroup.back));
        final name = tester.getTopLeft(
          find.descendant(of: row, matching: find.byType(RichText)).first,
        );
        final bar = tester.getTopLeft(
          find.descendant(of: row, matching: find.byType(ClipRRect)),
        );
        expect(bar.dy, greaterThan(name.dy));
      }
    });

    test('NFR-06 shapes outlined at 3:1; steps get stronger in order', () {
      for (final c in [RfColors.dark, RfColors.light]) {
        expect(contrastRatio(c.textMuted, c.surface), greaterThanOrEqualTo(3));
        final ratios = [
          for (final s in HeatStep.values)
            contrastRatio(heatColor(c, s), c.surface),
        ];
        for (var i = 1; i < ratios.length; i++) {
          expect(ratios[i], greaterThan(ratios[i - 1]), reason: '$ratios');
        }
      }
    });

    test('every drawn muscle has a group; neck is not drawn', () {
      final drawn = {
        ...drawnMuscles(FigureSide.front),
        ...drawnMuscles(FigureSide.back),
      };
      expect(drawn, {...Muscle.values}..remove(Muscle.neck));
    });
  });
}
