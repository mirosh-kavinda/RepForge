import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../core/metrics/units.dart';
import '../domain/progress_rules.dart';

const _minus = '−';

String rangeName(AppLocalizations l10n, ProgressRange r) => switch (r) {
  ProgressRange.weeks4 => l10n.range4w,
  ProgressRange.months3 => l10n.range3m,
  ProgressRange.year1 => l10n.range1y,
  ProgressRange.all => l10n.rangeAll,
};

String _n(num v, int decimals) =>
    NumberFormat.decimalPatternDigits(decimalDigits: decimals).format(v);

// A kg value in the user's unit, as text (AC6).
String massText(
  AppLocalizations l10n,
  double kg,
  UnitSystem u, {
  int decimals = 0,
}) => u == UnitSystem.metric
    ? l10n.loggerKg(_n(kg, decimals))
    : l10n.loggerLb(_n(kgToLb(kg), decimals));

// "+2.5 kg" / "−1 kg" / "same", from an already formatted magnitude.
String signed(AppLocalizations l10n, double delta, String Function(double) f) {
  final text = f(delta.abs());
  if (f(0) == text) return l10n.summarySame;
  return delta > 0 ? '+$text' : '$_minus$text';
}

// UI-08: the change over the range as a chip; the arrow and the sign carry
// the direction, colour only adds to it.
class ChangeChip extends StatelessWidget {
  const ChangeChip({
    required this.delta,
    required this.format,
    this.upIsGood = false,
    super.key,
  });

  final double delta;
  final String Function(double) format;
  final bool upIsGood;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final flat = format(0) == format(delta.abs());
    final up = !flat && delta > 0;
    final (fill, ink) = upIsGood && up
        ? (c.successTint, c.successOnTint)
        : (c.bg, c.textPrimary);
    final label = l10n.changeOverRange(signed(l10n, delta, format));
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(RfRadius.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: RfSpace.s12,
            vertical: RfSpace.s4,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                flat
                    ? Icons.trending_flat
                    : up
                    ? Icons.trending_up
                    : Icons.trending_down,
                size: RfSpace.s16,
                color: ink,
              ),
              const SizedBox(width: RfSpace.s4),
              Flexible(
                child: Text(label, style: t.labelStrong.copyWith(color: ink)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// AC7: what a touched point or bar shows; [noData] for a bar with no value
// (PRG-02 AC5).
String tooltipText(
  String locale,
  DateTime date,
  double value,
  String Function(double) format, {
  String? noData,
}) => '${DateFormat.MMMd(locale).format(date)}\n${noData ?? format(value)}';

class ChartLine {
  const ChartLine({
    required this.label,
    required this.points,
    required this.color,
    required this.format,
  });

  final String label;
  final List<ChartPoint> points;
  final Color color;
  final String Function(double) format;
}

// AC7: touch shows date and value; the picture is hidden from screen
// readers, which get [summary] instead.
class ProgressLineChart extends StatelessWidget {
  const ProgressLineChart({
    required this.lines,
    required this.summary,
    super.key,
  });

  final List<ChartLine> lines;
  final String summary;

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final locale = Localizations.localeOf(context).toString();
    final all = [for (final l in lines) ...l.points];
    final x0 = all.map((p) => p.date).reduce((a, b) => a.isBefore(b) ? a : b);
    double x(DateTime d) => d.difference(x0).inDays.toDouble();

    return Semantics(
      container: true,
      label: summary,
      excludeSemantics: true,
      child: SizedBox(
        height: RfSize.lineChartHeight,
        child: LineChart(
          LineChartData(
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: const FlTitlesData(show: false),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => c.surface,
                getTooltipItems: (spots) => [
                  for (final s in spots)
                    LineTooltipItem(
                      tooltipText(
                        locale,
                        x0.add(Duration(days: s.x.round())),
                        s.y,
                        lines[s.barIndex].format,
                      ),
                      t.label.copyWith(color: c.textPrimary),
                    ),
                ],
              ),
            ),
            lineBarsData: [
              for (final l in lines)
                LineChartBarData(
                  spots: [for (final p in l.points) FlSpot(x(p.date), p.value)],
                  color: l.color,
                  barWidth: RfSize.chartLineWidth,
                  dotData: const FlDotData(show: true),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProgressBarChart extends StatelessWidget {
  const ProgressBarChart({
    required this.points,
    required this.summary,
    required this.format,
    this.noData = const {},
    this.noDataText,
    this.maxY,
    super.key,
  });

  final List<ChartPoint> points;
  final String summary;
  final String Function(double) format;
  // Dates with no value: drawn as a dashed outline, so they differ from a 0
  // bar by shape, not colour; touching one shows [noDataText] (PRG-02 AC5).
  final Set<DateTime> noData;
  final String? noDataText;
  // A fixed top (100 for percentages) also draws a track behind every bar,
  // so each column can be touched, even an empty one.
  final double? maxY;

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final locale = Localizations.localeOf(context).toString();
    // UI-09 AC4: each week's start under its bar, thinned so none overlap.
    // Measured, since text size and script (Sinhala, Tamil) change both.
    final labelStyle = t.label.copyWith(color: c.textSecondary);
    final labels = [
      for (final p in points) DateFormat.MMMd(locale).format(p.date),
    ];
    var labelWidth = 0.0;
    var labelHeight = 0.0;
    for (final l in labels) {
      final painter = TextPainter(
        text: TextSpan(text: l, style: labelStyle),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      labelWidth = math.max(labelWidth, painter.width);
      labelHeight = math.max(labelHeight, painter.height);
      painter.dispose();
    }
    final reserved = labelHeight + RfSpace.s4;
    return Semantics(
      container: true,
      label: summary,
      excludeSemantics: true,
      child: SizedBox(
        height: RfSize.barChartHeight + reserved,
        child: LayoutBuilder(
          builder: (context, box) {
            // Bars spread evenly: about width / (n + 1) between centres.
            final every = math.max(
              1,
              ((labelWidth + RfSpace.s8) * (points.length + 1) / box.maxWidth)
                  .ceil(),
            );
            return BarChart(
              BarChartData(
                maxY: maxY,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: reserved,
                      getTitlesWidget: (v, meta) {
                        final i = v.toInt();
                        final last = points.length - 1;
                        if (i < 0 || i > last || (last - i) % every != 0) {
                          return const SizedBox.shrink();
                        }
                        // Bars sit at (i + 1) / (n + 1) of the width. The last
                        // label is shifted in to fit, so one that would meet
                        // it, or need shifting itself, is left out.
                        final x = (i + 1) * box.maxWidth / (points.length + 1);
                        if (i != last &&
                            (x - labelWidth / 2 < 0 ||
                                x + labelWidth / 2 + RfSpace.s8 >
                                    box.maxWidth - labelWidth)) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          space: RfSpace.s4,
                          // An end label is shifted in, not cut at the card's
                          // edge (large text).
                          fitInside: SideTitleFitInsideData.fromTitleMeta(
                            meta,
                            distanceFromEdge: 0,
                          ),
                          child: Text(
                            labels[i],
                            maxLines: 1,
                            softWrap: false,
                            style: labelStyle,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  allowTouchBarBackDraw: maxY != null,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => c.surface,
                    getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                      tooltipText(
                        locale,
                        points[group.x].date,
                        points[group.x].value,
                        format,
                        noData: noData.contains(points[group.x].date)
                            ? noDataText
                            : null,
                      ),
                      t.label.copyWith(color: c.textPrimary),
                    ),
                  ),
                ),
                barGroups: [
                  for (final (i, p) in points.indexed)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        if (noData.contains(p.date) && maxY != null)
                          BarChartRodData(
                            toY: maxY!,
                            color: c.surface,
                            width: RfSize.chartBarWidth,
                            borderRadius: BorderRadius.circular(RfRadius.xs),
                            borderSide: BorderSide(
                              color: c.textMuted,
                              width: RfStroke.thin,
                            ),
                            borderDashArray: const [4, 4],
                          )
                        else
                          BarChartRodData(
                            toY: noData.contains(p.date) ? 0 : p.value,
                            color: c.actionInk,
                            width: RfSize.chartBarWidth,
                            borderRadius: BorderRadius.circular(RfRadius.xs),
                            backDrawRodData: BackgroundBarChartRodData(
                              show: maxY != null,
                              toY: maxY,
                              color: c.divider,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// Section frame: title, optional action, body.
class ProgressSection extends StatelessWidget {
  const ProgressSection({
    required this.title,
    required this.children,
    this.action,
    super.key,
  });

  final String title;
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: RfSpace.s16),
      padding: const EdgeInsets.all(RfSpace.s16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(RfRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(header: true, child: Text(title, style: t.heading)),
              ?action,
            ],
          ),
          const SizedBox(height: RfSpace.s8),
          ...children,
        ],
      ),
    );
  }
}

// AC5: a sentence instead of an empty chart.
class ProgressNote extends StatelessWidget {
  const ProgressNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return Text(text, style: t.body.copyWith(color: c.textSecondary));
  }
}
