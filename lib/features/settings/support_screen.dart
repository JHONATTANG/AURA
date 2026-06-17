import 'package:flutter/material.dart';
import 'package:aura/shared/icons.dart';

import '../../shared/shared.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Soporte')),
      body: ListView(
        padding: const EdgeInsets.all(AuraSpacing.lg),
        children: [
          GlassCard(
            child: Column(children: [
              Icon(Icons.headset_mic, size: 40, color: c.accentPrimary),
              const SizedBox(height: AuraSpacing.sm),
              Text('Soporte técnico 24/7',
                  style: TextStyle(
                      color: c.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
              Text('Tiempo de respuesta < 2h',
                  style: TextStyle(color: c.textSecondary)),
            ]),
          ),
          const SizedBox(height: AuraSpacing.lg),
          Section(
            title: 'Canales',
            child: Column(children: [
              _channel(context, LucideIcons.phone, 'Teléfono', '+57 (800) 555-AURA'),
              const SizedBox(height: AuraSpacing.sm),
              _channel(context, LucideIcons.mail, 'Correo', 'soporte@aura.noxum.io'),
              const SizedBox(height: AuraSpacing.sm),
              _channel(context, Icons.chat_bubble_outline, 'Chat en vivo', 'Disponible ahora'),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _channel(BuildContext context, IconData icon, String title, String value) {
    final c = context.colors;
    return AppCard(
      onTap: () => AppFeedback.snack(context, '$title: $value'),
      child: Row(children: [
        Icon(icon, color: c.accentSecondary),
        const SizedBox(width: AuraSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w500)),
              Text(value, style: TextStyle(color: c.textSecondary, fontSize: 13)),
            ],
          ),
        ),
      ]),
    );
  }
}
