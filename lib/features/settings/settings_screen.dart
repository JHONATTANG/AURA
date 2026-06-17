import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aura/shared/icons.dart';

import '../../core/env/app_env.dart';
import '../../shared/shared.dart';
import '../auth/auth_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final mode = ref.watch(themeModeProvider);
    final user = ref.watch(authControllerProvider).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(AuraSpacing.lg),
        children: [
          AppCard(
            onTap: () => context.push('/profile'),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: c.accentPrimary.withValues(alpha: 0.2),
                  child: Icon(LucideIcons.user, color: c.accentPrimary),
                ),
                const SizedBox(width: AuraSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.fullName ?? 'Usuario',
                          style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600)),
                      Text(user?.email ?? '',
                          style: TextStyle(color: c.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                Icon(LucideIcons.chevronRight, color: c.textMuted),
              ],
            ),
          ),
          const SizedBox(height: AuraSpacing.lg),
          Section(
            title: 'Apariencia',
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tema', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                  const SizedBox(height: AuraSpacing.sm),
                  SegmentedControl<ThemeMode>(
                    options: const [
                      (ThemeMode.system, 'Sistema'),
                      (ThemeMode.light, 'Claro'),
                      (ThemeMode.dark, 'Oscuro'),
                    ],
                    value: mode,
                    onChanged: (m) => ref.read(themeModeProvider.notifier).set(m),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AuraSpacing.lg),
          Section(
            title: 'General',
            child: Column(
              children: [
                _tile(context, Icons.support_agent, 'Soporte', () => context.push('/support')),
                _tile(context, LucideIcons.info, 'Acerca de AURA', () => context.push('/about')),
                _tile(context, LucideIcons.wifiOff, 'Modo offline', () => context.push('/offline')),
              ],
            ),
          ),
          const SizedBox(height: AuraSpacing.lg),
          AppCard(
            onTap: () async {
              final ok = await AppFeedback.confirm(context,
                  title: 'Cerrar sesión',
                  message: '¿Deseas cerrar tu sesión?',
                  confirmLabel: 'Cerrar sesión',
                  destructive: true);
              if (ok) {
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              }
            },
            child: Row(
              children: [
                Icon(LucideIcons.logOut, color: c.danger),
                const SizedBox(width: AuraSpacing.md),
                Text('Cerrar sesión', style: TextStyle(color: c.danger)),
              ],
            ),
          ),
          const SizedBox(height: AuraSpacing.lg),
          Center(
            child: Text('AURA v${AuraConstantsRef.version} · ${Env.config.label}',
                style: TextStyle(color: c.textMuted, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AuraSpacing.sm),
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: c.textSecondary, size: 20),
            const SizedBox(width: AuraSpacing.md),
            Expanded(child: Text(label, style: TextStyle(color: c.textPrimary))),
            Icon(LucideIcons.chevronRight, color: c.textMuted),
          ],
        ),
      ),
    );
  }
}

// Evita import directo de constants en muchos sitios.
class AuraConstantsRef {
  static const version = '1.1.0';
}
