import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aura/shared/icons.dart';

import '../../shared/shared.dart';
import '../devices/device_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final devicesAsync = ref.watch(devicesProvider);
    final alertsAsync = ref.watch(alertsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AURA'),
        actions: [
          IconActionButton(
            icon: LucideIcons.bell,
            tooltip: 'Alertas',
            onPressed: () => context.go('/notifications'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: c.accentPrimary,
        foregroundColor: Colors.black87,
        onPressed: () => context.push('/qr-scanner'),
        icon: const Icon(Icons.qr_code_2),
        label: const Text('Vincular'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(devicesProvider),
        child: devicesAsync.when(
          loading: () => const LoadingState(label: 'Cargando incubadoras...'),
          error: (e, _) => ErrorStateView(
            message: e.toString(),
            onRetry: () => ref.invalidate(devicesProvider),
          ),
          data: (devices) {
            if (devices.isEmpty) {
              return EmptyState(
                icon: LucideIcons.box,
                title: 'Aún no tienes incubadoras',
                message: 'Escanea el QR de tu incubadora AURA para vincularla a tu cuenta.',
                ctaLabel: 'Escanear QR',
                onCta: () => context.push('/qr-scanner'),
              );
            }
            final activeAlerts = alertsAsync.value ?? const [];
            return ListView(
              padding: const EdgeInsets.all(AuraSpacing.lg),
              children: [
                _SummaryCard(deviceCount: devices.length),
                const SizedBox(height: AuraSpacing.lg),
                Text('Mis incubadoras',
                    style: TextStyle(
                        color: c.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: AuraSpacing.sm),
                ...devices.map((d) {
                  final count = activeAlerts
                      .where((a) => a.deviceId == d.id && a.isActive)
                      .length;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AuraSpacing.md),
                    child: DeviceCard(
                      device: d,
                      activeAlerts: count,
                      onTap: () => context.push('/device/${d.id}'),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int deviceCount;
  const _SummaryCard({required this.deviceCount});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GlassCard(
      child: Row(
        children: [
          Expanded(
            child: _stat(context, '$deviceCount', 'Incubadoras', c.accentPrimary),
          ),
          Container(width: 1, height: 36, color: c.border),
          Expanded(child: _stat(context, '98%', 'Eficiencia', c.accentSecondary)),
          Container(width: 1, height: 36, color: c.border),
          Expanded(child: _stat(context, '24°C', 'Temp. prom.', c.warning)),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label, Color color) {
    final c = context.colors;
    return Column(
      children: [
        Text(value,
            style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: c.textSecondary, fontSize: 12)),
      ],
    );
  }
}
