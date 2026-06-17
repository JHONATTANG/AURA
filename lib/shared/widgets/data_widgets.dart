import 'package:flutter/material.dart';
import 'package:aura/shared/icons.dart';

import '../../domain/entities/device.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/app_event.dart';
import '../../domain/entities/enums.dart';
import '../theme/aura_colors.dart';
import '../theme/aura_spacing.dart';
import 'charts.dart';
import 'containers.dart';
import 'status.dart';

/// Tarjeta de sensor con sparkline opcional (MCD §9.4).
class SensorCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color glow;
  final List<double>? spark;

  const SensorCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.unit = '',
    required this.glow,
    this.spark,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AuraSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AuraRadii.lg),
        border: Border.all(color: c.border),
      ),
      child: Stack(
        children: [
          if (spark != null && spark!.length > 1)
            Positioned.fill(
              top: 30,
              child: Opacity(opacity: 0.6, child: Sparkline(values: spark!, color: glow)),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: glow.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AuraRadii.sm),
                ),
                child: Icon(icon, size: 16, color: glow),
              ),
              const SizedBox(height: AuraSpacing.sm),
              Text(label, style: TextStyle(color: c.textSecondary, fontSize: 11)),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(value,
                        style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    if (unit.isNotEmpty)
                      Text(' $unit', style: TextStyle(color: c.textMuted, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DeviceCard extends StatelessWidget {
  final Device device;
  final VoidCallback? onTap;
  final int activeAlerts;
  const DeviceCard({super.key, required this.device, this.onTap, this.activeAlerts = 0});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final health = device.health.name;
    final healthColor = c.healthColor(health);
    final t = device.lastTelemetry;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AuraSpacing.md),
            decoration: BoxDecoration(
              color: healthColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AuraRadii.md),
            ),
            child: Icon(LucideIcons.box, color: healthColor),
          ),
          const SizedBox(width: AuraSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(device.name,
                    style: TextStyle(
                        color: c.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  t != null
                      ? '${t.temperature}°C · ${t.humidity}% HR'
                      : 'Sin lecturas recientes',
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: AuraSpacing.sm),
                Row(
                  children: [
                    ConnectivityChip(state: device.connectivity),
                    if (activeAlerts > 0) ...[
                      const SizedBox(width: 8),
                      StatusBadge(label: '$activeAlerts alerta(s)', color: c.danger),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, color: c.textMuted),
        ],
      ),
    );
  }
}

class SubsystemTile extends StatelessWidget {
  final SubsystemKey subsystem;
  final String stateLabel;
  final bool active;
  final VoidCallback? onTap;
  const SubsystemTile({
    super.key,
    required this.subsystem,
    required this.stateLabel,
    required this.active,
    this.onTap,
  });

  IconData get _icon => switch (subsystem) {
        SubsystemKey.lighting => LucideIcons.sun,
        SubsystemKey.ventilation => Icons.air,
        SubsystemKey.sound => Icons.music_note,
        SubsystemKey.climate => LucideIcons.thermometer,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = active ? c.accentPrimary : c.textMuted;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(_icon, color: color),
          const SizedBox(width: AuraSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subsystem.label,
                    style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600)),
                Text(stateLabel, style: TextStyle(color: c.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, color: c.textMuted),
        ],
      ),
    );
  }
}

class AlertCard extends StatelessWidget {
  final DeviceAlert alert;
  final VoidCallback? onResolve;
  final VoidCallback? onTap;
  const AlertCard({super.key, required this.alert, this.onResolve, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = switch (alert.severity) {
      Severity.error => c.danger,
      Severity.warning => c.warning,
      Severity.info => c.accentSecondary,
    };
    return AppCard(
      onTap: onTap,
      accent: alert.isActive ? color.withValues(alpha: 0.4) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_active, size: 18, color: color),
              const SizedBox(width: AuraSpacing.sm),
              Expanded(
                child: Text(alert.deviceName,
                    style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600)),
              ),
              if (!alert.isActive)
                StatusBadge(
                    label: alert.status == AlertStatus.autoResolved ? 'Auto-resuelta' : 'Resuelta',
                    color: c.success),
            ],
          ),
          const SizedBox(height: AuraSpacing.sm),
          Text(alert.message, style: TextStyle(color: c.textSecondary, fontSize: 13)),
          if (alert.isActive && onResolve != null) ...[
            const SizedBox(height: AuraSpacing.md),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onResolve,
                icon: Icon(LucideIcons.check, size: 16, color: c.accentPrimary),
                label: Text('Marcar resuelta', style: TextStyle(color: c.accentPrimary)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class EventRow extends StatelessWidget {
  final AppEvent event;
  const EventRow({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = switch (event.severity) {
      Severity.error => c.danger,
      Severity.warning => c.warning,
      Severity.info => c.accentSecondary,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AuraSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.activity, size: 16, color: color),
          const SizedBox(width: AuraSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.message, style: TextStyle(color: c.textPrimary, fontSize: 13)),
                Text('${event.type} · ${_fmt(event.time)}',
                    style: TextStyle(color: c.textMuted, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _fmt(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.day)}/${two(t.month)} ${two(t.hour)}:${two(t.minute)}';
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const InfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: c.textSecondary, fontSize: 13)),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
