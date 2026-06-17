import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:aura/shared/icons.dart';

import '../../shared/shared.dart';

class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modo offline')),
      body: EmptyState(
        icon: LucideIcons.wifiOff,
        title: 'Estás sin conexión',
        message:
            'AURA funciona offline: ves los últimos datos guardados y tus cambios se sincronizan al reconectar (vía WiFi o Bluetooth).',
        ctaLabel: 'Volver al inicio',
        onCta: () => context.go('/home'),
      ),
    );
  }
}
