import 'package:flutter/material.dart';
import 'package:aura/shared/icons.dart';

import '../../domain/entities/enums.dart';
import '../theme/aura_colors.dart';
import '../theme/aura_spacing.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const StatusBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AuraSpacing.md, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AuraRadii.pill),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class ConnectivityChip extends StatelessWidget {
  final ConnectivityState state;
  const ConnectivityChip({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (label, icon, color) = switch (state) {
      ConnectivityState.online => ('WiFi', LucideIcons.wifi, c.accentSecondary),
      ConnectivityState.ble => ('Bluetooth', LucideIcons.bluetooth, c.accentPrimary),
      ConnectivityState.offline => ('Sin conexión', LucideIcons.wifiOff, c.textMuted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AuraSpacing.md, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AuraRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class LastSyncChip extends StatelessWidget {
  final DateTime? lastSync;
  const LastSyncChip({super.key, this.lastSync});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final txt = lastSync == null
        ? 'Sin sincronizar'
        : 'Últ. sinc: ${_ago(lastSync!)}';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.clock, size: 12, color: c.textMuted),
        const SizedBox(width: 4),
        Text(txt, style: TextStyle(color: c.textMuted, fontSize: 11)),
      ],
    );
  }

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'ahora';
    if (d.inMinutes < 60) return 'hace ${d.inMinutes} min';
    if (d.inHours < 24) return 'hace ${d.inHours} h';
    return 'hace ${d.inDays} d';
  }
}
