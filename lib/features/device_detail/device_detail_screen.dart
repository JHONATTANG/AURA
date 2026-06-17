import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aura/shared/icons.dart';

import '../../domain/entities/enums.dart';
import '../../domain/entities/telemetry.dart';
import '../../shared/shared.dart';
import '../devices/device_providers.dart';
import '../devices/devices_screen.dart';

class DeviceDetailScreen extends ConsumerWidget {
  final String deviceId;
  const DeviceDetailScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final deviceAsync = ref.watch(deviceProvider(deviceId));
    final live = ref.watch(liveTelemetryProvider(deviceId));

    return Scaffold(
      appBar: AppBar(
        title: deviceAsync.maybeWhen(
          data: (d) => Text(d.name),
          orElse: () => const Text('Incubadora'),
        ),
        actions: [
          IconActionButton(
              icon: Icons.bar_chart,
              tooltip: 'Gráficas',
              onPressed: () => context.push('/device/$deviceId/charts')),
          IconActionButton(
              icon: Icons.tune,
              tooltip: 'Configuración',
              onPressed: () => context.push('/device/$deviceId/config')),
          PopupMenuButton<String>(
            onSelected: (v) async {
              final d = deviceAsync.value;
              if (v == 'rename' && d != null) {
                await DeviceActions.rename(context, ref, deviceId, d.name);
              } else if (v == 'info') {
                if (context.mounted) context.push('/device/$deviceId/info');
              } else if (v == 'logs') {
                if (context.mounted) context.push('/device/$deviceId/logs');
              } else if (v == 'unbind') {
                final done = await DeviceActions.unbind(context, ref, deviceId);
                if (done && context.mounted) context.go('/devices');
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'info', child: Text('Ficha técnica')),
              PopupMenuItem(value: 'logs', child: Text('Log de eventos')),
              PopupMenuItem(value: 'rename', child: Text('Renombrar')),
              PopupMenuItem(value: 'unbind', child: Text('Desvincular')),
            ],
          ),
        ],
      ),
      body: deviceAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorStateView(
            message: e.toString(), onRetry: () => ref.invalidate(deviceProvider(deviceId))),
        data: (device) {
          // Telemetría: vivo si llega, si no el último conocido (offline).
          final t = live.maybeWhen(data: (p) => p, orElse: () => device.lastTelemetry);
          return ListView(
            padding: const EdgeInsets.all(AuraSpacing.lg),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ConnectivityChip(state: device.connectivity),
                  LastSyncChip(lastSync: device.lastSeenAt),
                ],
              ),
              if (device.connectivity == ConnectivityState.offline)
                Padding(
                  padding: const EdgeInsets.only(top: AuraSpacing.md),
                  child: _OfflineNote(),
                ),
              const SizedBox(height: AuraSpacing.lg),
              if (t == null)
                const EmptyState(
                  icon: LucideIcons.activity,
                  title: 'Aún no hay datos',
                  message:
                      'Mantén tu incubadora conectada por Bluetooth o WiFi para registrar lecturas.',
                )
              else
                _SensorGrid(t: t),
              const SizedBox(height: AuraSpacing.lg),
              Text('Subsistemas',
                  style: TextStyle(
                      color: c.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: AuraSpacing.sm),
              SubsystemTile(
                subsystem: SubsystemKey.lighting,
                stateLabel: (t?.lightOn ?? false) ? 'Encendida' : 'Apagada',
                active: t?.lightOn ?? false,
                onTap: () => context.push('/device/$deviceId/subsystem/lighting'),
              ),
              const SizedBox(height: AuraSpacing.sm),
              SubsystemTile(
                subsystem: SubsystemKey.ventilation,
                stateLabel: (t?.fanOn ?? false) ? 'En marcha' : 'Detenida',
                active: t?.fanOn ?? false,
                onTap: () => context.push('/device/$deviceId/subsystem/ventilation'),
              ),
              const SizedBox(height: AuraSpacing.sm),
              SubsystemTile(
                subsystem: SubsystemKey.sound,
                stateLabel: 'Configurar',
                active: false,
                onTap: () => context.push('/device/$deviceId/subsystem/sound'),
              ),
              const SizedBox(height: AuraSpacing.sm),
              SubsystemTile(
                subsystem: SubsystemKey.climate,
                stateLabel: 'Temp/Humedad/Riego',
                active: (t?.pumpOn ?? false),
                onTap: () => context.push('/device/$deviceId/subsystem/climate'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SensorGrid extends StatelessWidget {
  final TelemetryPoint t;
  const _SensorGrid({required this.t});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cards = [
      SensorCard(icon: LucideIcons.thermometer, label: 'Temperatura', value: '${t.temperature}', unit: '°C', glow: c.warning),
      SensorCard(icon: LucideIcons.droplet, label: 'Humedad', value: '${t.humidity}', unit: '%', glow: c.accentSecondary),
      SensorCard(icon: Icons.water, label: 'Nivel agua', value: '${t.waterLevel}', unit: '%', glow: c.accentPrimary),
      SensorCard(icon: Icons.science, label: 'pH', value: '${t.ph}', glow: c.accentSecondary),
      SensorCard(icon: Icons.bolt, label: 'EC', value: '${t.ec}', unit: 'mS', glow: c.accentPrimary),
      SensorCard(icon: LucideIcons.sun, label: 'Iluminación', value: t.lightOn ? 'ON' : 'OFF', glow: c.warning),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AuraSpacing.md,
      crossAxisSpacing: AuraSpacing.md,
      childAspectRatio: 1.5,
      children: cards,
    );
  }
}

class _OfflineNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AuraSpacing.md),
      decoration: BoxDecoration(
        color: c.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AuraRadii.md),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.wifiOff, size: 16, color: c.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Mostrando últimos valores conocidos (fuera de rango).',
                style: TextStyle(color: c.warning, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
