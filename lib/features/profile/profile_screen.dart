import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura/shared/icons.dart';

import '../../shared/shared.dart';
import '../auth/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(
        padding: const EdgeInsets.all(AuraSpacing.lg),
        children: [
          Section(
            title: 'Datos de la cuenta',
            child: AppCard(
              child: Column(children: [
                InfoRow(label: 'Nombre', value: user?.fullName ?? '—'),
                InfoRow(label: 'Correo', value: user?.email ?? '—'),
                InfoRow(label: 'Rol', value: user?.role ?? 'owner'),
                InfoRow(
                    label: 'Email verificado',
                    value: (user?.emailVerified ?? false) ? 'Sí' : 'No'),
              ]),
            ),
          ),
          const SizedBox(height: AuraSpacing.lg),
          Section(
            title: 'Seguridad',
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(LucideIcons.shieldCheck, color: context.colors.accentPrimary, size: 18),
                    const SizedBox(width: 8),
                    Text('Sesión protegida con JWT',
                        style: TextStyle(color: context.colors.textPrimary)),
                  ]),
                  const SizedBox(height: AuraSpacing.md),
                  SecondaryButton(
                    label: 'Cambiar contraseña',
                    icon: LucideIcons.lock,
                    onPressed: () =>
                        AppFeedback.snack(context, 'Disponible al conectar el backend.'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
