import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/env/app_env.dart';
import '../../shared/shared.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de AURA')),
      body: ListView(
        padding: const EdgeInsets.all(AuraSpacing.lg),
        children: [
          Center(
            child: Column(
              children: [
                Icon(Icons.eco, size: 56, color: c.accentPrimary),
                const SizedBox(height: AuraSpacing.md),
                Text('AURA',
                    style: TextStyle(
                        color: c.textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
                Text('Incubadoras Inteligentes IoT · Noxum Soluciones',
                    style: TextStyle(color: c.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: AuraSpacing.xl),
          AppCard(
            child: Column(children: [
              const InfoRow(label: 'Versión', value: AuraConstants.appVersion),
              const InfoRow(label: 'Build', value: AuraConstants.buildNumber),
              InfoRow(label: 'Entorno', value: Env.config.label),
            ]),
          ),
          const SizedBox(height: AuraSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Legal', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                const SizedBox(height: AuraSpacing.sm),
                Text('Términos y condiciones · Política de privacidad · Licencias',
                    style: TextStyle(color: c.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
