import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/telemetry.dart';
import '../../shared/shared.dart';
import '../devices/device_providers.dart';

class ChartsScreen extends ConsumerStatefulWidget {
  final String deviceId;
  const ChartsScreen({super.key, required this.deviceId});
  @override
  ConsumerState<ChartsScreen> createState() => _State();
}

class _State extends ConsumerState<ChartsScreen> {
  int _days = 7;
  TelemetryMetric _metric = TelemetryMetric.temperature;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final async = ref.watch(historyProvider((id: widget.deviceId, days: _days)));
    return Scaffold(
      appBar: AppBar(title: const Text('Gráficas e historial')),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorStateView(
            message: e.toString(),
            onRetry: () =>
                ref.invalidate(historyProvider((id: widget.deviceId, days: _days)))),
        data: (points) {
          if (points.isEmpty) {
            return const EmptyState(
              icon: Icons.show_chart,
              title: 'Aún no hay datos',
              message:
                  'Mantén tu incubadora conectada para registrar el historial de lecturas.',
            );
          }
          final values = points.map((p) => p.metric(_metric)).toList();
          return ListView(
            padding: const EdgeInsets.all(AuraSpacing.lg),
            children: [
              SegmentedControl<int>(
                options: const [(1, 'Día'), (7, 'Semana'), (30, 'Mes')],
                value: _days,
                onChanged: (v) => setState(() => _days = v),
              ),
              const SizedBox(height: AuraSpacing.md),
              Wrap(
                spacing: 8,
                children: TelemetryMetric.values.map((m) {
                  final sel = m == _metric;
                  return ChoiceChip(
                    label: Text(m.label),
                    selected: sel,
                    onSelected: (_) => setState(() => _metric = m),
                    selectedColor: c.accentPrimary.withValues(alpha: 0.2),
                    labelStyle:
                        TextStyle(color: sel ? c.accentPrimary : c.textSecondary),
                    backgroundColor: c.surface,
                    side: BorderSide(color: c.border),
                  );
                }).toList(),
              ),
              const SizedBox(height: AuraSpacing.lg),
              Section(
                title: '${_metric.label} · últimos $_days día(s)',
                child: AppCard(
                  child: SizedBox(
                    height: 220,
                    child: LineHistoryChart(
                      values: values,
                      color: c.accentSecondary,
                      unit: _metric.unit,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AuraSpacing.lg),
              Section(
                title: 'Mapa de calor (hora × día)',
                child: AppCard(
                  child: _buildHeatmap(context, points),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeatmap(BuildContext context, List<TelemetryPoint> points) {
    // Agrupa por día y hora.
    final byDayHour = <String, Map<int, List<double>>>{};
    for (final p in points) {
      final dayKey = '${p.time.month}/${p.time.day}';
      byDayHour.putIfAbsent(dayKey, () => {});
      byDayHour[dayKey]!.putIfAbsent(p.time.hour, () => []).add(p.metric(_metric));
    }
    final days = byDayHour.keys.toList();
    final matrix = <List<double?>>[];
    double min = double.infinity, max = -double.infinity;
    for (final day in days) {
      final row = <double?>[];
      for (var h = 0; h < 24; h++) {
        final vals = byDayHour[day]![h];
        if (vals == null || vals.isEmpty) {
          row.add(null);
        } else {
          final avg = vals.reduce((a, b) => a + b) / vals.length;
          row.add(avg);
          if (avg < min) min = avg;
          if (avg > max) max = avg;
        }
      }
      matrix.add(row);
    }
    if (min == double.infinity) {
      min = 0;
      max = 1;
    }
    return Heatmap(matrix: matrix, min: min, max: max, dayLabels: days);
  }
}
