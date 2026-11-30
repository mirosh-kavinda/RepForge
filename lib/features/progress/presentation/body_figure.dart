import 'package:flutter/material.dart';

import '../../../app/theme/rf_tokens.dart';
import '../../library/domain/exercise.dart';
import '../domain/muscle_rules.dart';

// PRG-03 AC5: the fill for each heat step, from the theme's tokens. None is
// the card itself (the outline shows the shape), so each step stands out more
// than the one before in both themes.
Color heatColor(RfColors c, HeatStep s) => switch (s) {
  HeatStep.none => c.surface,
  HeatStep.light => c.actionTint,
  HeatStep.medium => Color.lerp(c.actionTint, c.actionFill, 0.5)!,
  HeatStep.full => c.actionFill,
};

enum FigureSide { front, back }

typedef _Shape = (Muscle?, Rect, double);

// Simple blocks on a 120 × 190 grid, like the design canvas. Null = head.
const _head = (null, Rect.fromLTWH(49, 5, 22, 22), 11.0);
const List<_Shape> _frontShapes = [
  _head,
  (Muscle.shoulders, Rect.fromLTWH(25, 33, 18, 18), 9),
  (Muscle.shoulders, Rect.fromLTWH(77, 33, 18, 18), 9),
  (Muscle.chest, Rect.fromLTWH(44, 38, 15, 20), 6),
  (Muscle.chest, Rect.fromLTWH(61, 38, 15, 20), 6),
  (Muscle.biceps, Rect.fromLTWH(24, 53, 10, 24), 5),
  (Muscle.biceps, Rect.fromLTWH(86, 53, 10, 24), 5),
  (Muscle.forearms, Rect.fromLTWH(20, 80, 9, 26), 4),
  (Muscle.forearms, Rect.fromLTWH(91, 80, 9, 26), 4),
  (Muscle.abdominals, Rect.fromLTWH(48, 61, 24, 32), 6),
  (Muscle.abductors, Rect.fromLTWH(39, 95, 6, 14), 3),
  (Muscle.abductors, Rect.fromLTWH(75, 95, 6, 14), 3),
  (Muscle.quadriceps, Rect.fromLTWH(45, 108, 13, 40), 6),
  (Muscle.quadriceps, Rect.fromLTWH(62, 108, 13, 40), 6),
  (Muscle.adductors, Rect.fromLTWH(56, 96, 8, 20), 3),
  (Muscle.calves, Rect.fromLTWH(46, 152, 10, 30), 5),
  (Muscle.calves, Rect.fromLTWH(64, 152, 10, 30), 5),
];
const List<_Shape> _backShapes = [
  _head,
  (Muscle.traps, Rect.fromLTWH(44, 29, 32, 10), 5),
  (Muscle.shoulders, Rect.fromLTWH(25, 33, 18, 18), 9),
  (Muscle.shoulders, Rect.fromLTWH(77, 33, 18, 18), 9),
  (Muscle.middleBack, Rect.fromLTWH(48, 41, 24, 18), 5),
  (Muscle.lats, Rect.fromLTWH(41, 44, 7, 26), 3),
  (Muscle.lats, Rect.fromLTWH(72, 44, 7, 26), 3),
  (Muscle.lowerBack, Rect.fromLTWH(50, 61, 20, 18), 5),
  (Muscle.triceps, Rect.fromLTWH(24, 53, 10, 24), 5),
  (Muscle.triceps, Rect.fromLTWH(86, 53, 10, 24), 5),
  (Muscle.forearms, Rect.fromLTWH(20, 80, 9, 26), 4),
  (Muscle.forearms, Rect.fromLTWH(91, 80, 9, 26), 4),
  (Muscle.glutes, Rect.fromLTWH(44, 82, 32, 22), 8),
  (Muscle.hamstrings, Rect.fromLTWH(45, 108, 13, 40), 6),
  (Muscle.hamstrings, Rect.fromLTWH(62, 108, 13, 40), 6),
  (Muscle.calves, Rect.fromLTWH(46, 152, 10, 30), 5),
  (Muscle.calves, Rect.fromLTWH(64, 152, 10, 30), 5),
];

// Muscles each side draws; neck is on neither (edge).
Set<Muscle> drawnMuscles(FigureSide side) => {
  for (final (m, _, _) in side == FigureSide.front ? _frontShapes : _backShapes)
    ?m,
};

// Decorative for screen readers: the section gives one summary (AC5).
class BodyFigure extends StatelessWidget {
  const BodyFigure({required this.side, required this.sets, super.key});

  static const aspect = 120 / 190;

  final FigureSide side;
  final Map<Muscle, double> sets;

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: aspect,
        child: CustomPaint(
          painter: _FigurePainter(
            shapes: side == FigureSide.front ? _frontShapes : _backShapes,
            fill: (m) =>
                m == null ? c.border : heatColor(c, heatStep(sets[m] ?? 0)),
            outline: c.textMuted,
          ),
        ),
      ),
    );
  }
}

class _FigurePainter extends CustomPainter {
  _FigurePainter({
    required this.shapes,
    required this.fill,
    required this.outline,
  });

  final List<_Shape> shapes;
  final Color Function(Muscle?) fill;
  // Keeps every shape at 3:1 against the card, whatever its fill (NFR-06).
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120, size.height / 190);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = outline;
    for (final (m, r, radius) in shapes) {
      final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
      canvas
        ..drawRRect(rr, Paint()..color = fill(m))
        ..drawRRect(rr, stroke);
    }
  }

  @override
  bool shouldRepaint(_FigurePainter old) => true;
}
