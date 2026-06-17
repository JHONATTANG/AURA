import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/aura_colors.dart';
import '../theme/aura_spacing.dart';

/// NOTA (MCD §8): la app usa fl_chart para sparklines e históricos. El objetivo
/// de producción para gráficas avanzadas/drill-down es Apache ECharts
/// (flutter_echarts, requiere webview por plataforma); ver README "Próximos pasos".

class Sparkline extends StatelessWidget {
  final List<double> values;
  final Color color;
  const Sparkline({super.key, required this.values, required this.color});

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return const SizedBox.shrink();
    final spots = [
      for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i])
    ];
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
                show: true, color: color.withValues(alpha: 0.18)),
          ),
        ],
      ),
    );
  }
}

class LineHistoryChart extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double? minThreshold;
  final double? maxThreshold;
  final String unit;

  const LineHistoryChart({
    super.key,
    required this.values,
    required this.color,
    this.minThreshold,
    this.maxThreshold,
    this.unit = '',
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (values.isEmpty) return const SizedBox.shrink();
    final spots = [
      for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i])
    ];
    final extraLines = <HorizontalLine>[
      if (maxThreshold != null)
        HorizontalLine(y: maxThreshold!, color: c.danger.withValues(alpha: 0.6), strokeWidth: 1, dashArray: [6, 4]),
      if (minThreshold != null)
        HorizontalLine(y: minThreshold!, color: c.warning.withValues(alpha: 0.6), strokeWidth: 1, dashArray: [6, 4]),
    ];

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(color: c.border, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 38,
              getTitlesWidget: (v, _) => Text(v.toStringAsFixed(0),
                  style: TextStyle(color: c.textMuted, fontSize: 10)),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(horizontalLines: extraLines),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => c.bgElevated,
            getTooltipItems: (items) => items
                .map((it) => LineTooltipItem(
                    '${it.y.toStringAsFixed(1)}$unit',
                    TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600)))
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: true, color: color.withValues(alpha: 0.12)),
          ),
        ],
      ),
    );
  }
}

/// Mapa de calor hora×día (MCD §8.3). matrix[day][hour] con valores; nulos = sin dato.
class Heatmap extends StatelessWidget {
  final List<List<double?>> matrix; // [day][24]
  final double min;
  final double max;
  final List<String> dayLabels;

  const Heatmap({
    super.key,
    required this.matrix,
    required this.min,
    required this.max,
    required this.dayLabels,
  });

  Color _cellColor(BuildContext context, double? v) {
    final c = context.colors;
    if (v == null) return c.surface;
    final t = ((v - min) / (max - min)).clamp(0.0, 1.0);
    // cian → verde → ámbar → rojo (MCD §8.3)
    if (t < 0.5) {
      return Color.lerp(c.accentSecondary, c.success, t * 2)!.withValues(alpha: 0.85);
    }
    return Color.lerp(c.warning, c.danger, (t - 0.5) * 2)!.withValues(alpha: 0.9);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var d = 0; d < matrix.length; d++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: Row(
              children: [
                SizedBox(
                  width: 38,
                  child: Text(d < dayLabels.length ? dayLabels[d] : '',
                      style: TextStyle(color: c.textMuted, fontSize: 9)),
                ),
                Expanded(
                  child: Row(
                    children: [
                      for (var h = 0; h < matrix[d].length; h++)
                        Expanded(
                          child: Container(
                            height: 12,
                            margin: const EdgeInsets.symmetric(horizontal: 0.5),
                            decoration: BoxDecoration(
                              color: _cellColor(context, matrix[d][h]),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: AuraSpacing.sm),
        Row(
          children: [
            const SizedBox(width: 38),
            Text('00h', style: TextStyle(color: c.textMuted, fontSize: 9)),
            const Spacer(),
            Text('12h', style: TextStyle(color: c.textMuted, fontSize: 9)),
            const Spacer(),
            Text('23h', style: TextStyle(color: c.textMuted, fontSize: 9)),
          ],
        ),
      ],
    );
  }
}
