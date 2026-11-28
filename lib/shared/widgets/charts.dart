import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../labels.dart';

class ChartPoint {
  const ChartPoint(this.date, this.value, {this.label});
  final DateTime date;
  final double value;
  final String? label;
}

/// Bar chart with labelled x axis and touch tooltips.
class AppBarChart extends StatelessWidget {
  const AppBarChart({
    super.key,
    required this.points,
    required this.xLabel,
    required this.valueLabel,
    this.color,
    this.height = 180,
    this.labelEvery,
  });

  final List<ChartPoint> points;
  final String Function(ChartPoint p) xLabel;
  final String Function(double v) valueLabel;
  final Color? color;
  final double height;

  /// Show every n-th x label (auto when null).
  final int? labelEvery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.primary;
    final maxY = points.fold(0.0, (a, p) => math.max(a, p.value));
    if (points.isEmpty || maxY <= 0) return _NoData(height: height);
    final every = labelEvery ?? math.max(1, (points.length / 7).ceil());
    final barWidth = (260 / points.length).clamp(4.0, 22.0);
    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: maxY * 1.15,
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 3,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: context.colors.cardBorder, strokeWidth: 1, dashArray: [4, 4]),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                interval: maxY / 3,
                getTitlesWidget: (v, meta) {
                  // The axis max (maxY * 1.15) would repeat a nearby label.
                  if (v == meta.max && v != 0) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(valueLabel(v), style: _axisStyle(theme)),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 26,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  if (i < 0 || i >= points.length || i % every != 0) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(xLabel(points[i]), style: _axisStyle(theme)),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => theme.colorScheme.surfaceContainerHighest,
              getTooltipItem: (group, _, rod, _) {
                final p = points[group.x];
                return BarTooltipItem(
                  '${p.label ?? fmtDate(context, p.date)}\n',
                  theme.textTheme.labelSmall!,
                  children: [
                    TextSpan(
                      text: valueLabel(p.value),
                      style: theme.textTheme.titleSmall?.copyWith(color: c),
                    ),
                  ],
                );
              },
            ),
          ),
          barGroups: [
            for (var i = 0; i < points.length; i++)
              BarChartGroupData(x: i, barRods: [
                BarChartRodData(
                  toY: points[i].value,
                  width: barWidth,
                  color: c,
                  borderRadius: BorderRadius.circular(barWidth / 3),
                ),
              ]),
          ],
        ),
        duration: const Duration(milliseconds: 350),
      ),
    );
  }
}

/// Line chart over time (x = days since first point).
class AppLineChart extends StatelessWidget {
  const AppLineChart({
    super.key,
    required this.points,
    required this.valueLabel,
    this.color,
    this.height = 200,
  });

  final List<ChartPoint> points;
  final String Function(double v) valueLabel;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.primary;
    if (points.isEmpty) return _NoData(height: height);
    final origin = points.first.date;
    double x(DateTime d) => d.difference(origin).inHours / 24.0;
    final spots = [for (final p in points) FlSpot(x(p.date), p.value)];
    final minY = points.map((p) => p.value).reduce(math.min);
    final maxY = points.map((p) => p.value).reduce(math.max);
    final pad = math.max(1.0, (maxY - minY) * 0.15);
    final spanX = math.max(1.0, spots.last.x);
    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: math.max(0, minY - pad),
          maxY: maxY + pad,
          minX: points.length == 1 ? -1 : 0,
          maxX: points.length == 1 ? 1 : spanX,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: context.colors.cardBorder, strokeWidth: 1, dashArray: [4, 4]),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                getTitlesWidget: (v, meta) {
                  if (v == meta.max || v == meta.min) return const SizedBox.shrink();
                  return SideTitleWidget(
                      meta: meta, child: Text(valueLabel(v), style: _axisStyle(theme)));
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 26,
                interval: points.length == 1 ? 1 : math.max(1.0, spanX / 4),
                getTitlesWidget: (v, meta) {
                  if (points.length == 1 && v != 0) return const SizedBox.shrink();
                  final d = origin.add(Duration(hours: (v * 24).round()));
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(fmtDateShort(context, d), style: _axisStyle(theme)),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => theme.colorScheme.surfaceContainerHighest,
              getTooltipItems: (spots) => [
                for (final s in spots)
                  LineTooltipItem(
                    '${fmtDate(context, points[s.spotIndex].date)}\n',
                    theme.textTheme.labelSmall!,
                    children: [
                      TextSpan(
                          text: valueLabel(s.y),
                          style: theme.textTheme.titleSmall?.copyWith(color: c)),
                    ],
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              preventCurveOverShooting: true,
              color: c,
              barWidth: 3,
              dotData: FlDotData(show: points.length < 30),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.withValues(alpha: 0.28), c.withValues(alpha: 0.0)],
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 350),
      ),
    );
  }
}

TextStyle _axisStyle(ThemeData theme) =>
    TextStyle(fontSize: 10.5, color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600);

class _NoData extends StatelessWidget {
  const _NoData({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: height,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 6),
            Text(context.l10n.noDataForPeriod,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
