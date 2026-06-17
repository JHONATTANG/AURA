import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aura/shared/icons.dart';

import '../../data/providers.dart';
import '../../shared/shared.dart';
import 'device_providers.dart';

class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesAsync = ref.watch(devicesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dispositivos'),
        actions: [
          IconActionButton(
            icon: LucideIcons.plus,
            tooltip: 'Vincular',
            onPressed: () => context.push('/qr-scanner'),
          ),
        ],
      ),
      body: devicesAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorStateView(
            message: e.toString(), onRetry: () => ref.invalidate(devicesProvider)),
        data: (devices) {
          if (devices.isEmpty) {
            return EmptyState(
              icon: LucideIcons.box,
              title: 'Sin dispositivos',
              message: 'Vincula tu primera incubadora escaneando su QR.',
              ctaLabel: 'Escanear QR',
              onCta: () => context.push('/qr-scanner'),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AuraSpacing.lg),
            children: devices
                .map((d) => Padding(
                      padding: const EdgeInsets.only(bottom: AuraSpacing.md),
                      child: DeviceCard(
                        device: d,
                        onTap: () => context.push('/device/${d.id}'),
                      ),
                    ))
                .toList(),
          );
        },
      ),
    );
  }
}

/// Acciones de dispositivo reutilizables (renombrar/desvincular).
class DeviceActions {
  static Future<void> rename(BuildContext context, WidgetRef ref, String id, String current) async {
    final ctrl = TextEditingController(text: current);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final c = ctx.colors;
        return AlertDialog(
          backgroundColor: c.bgElevated,
          title: Text('Renombrar', style: TextStyle(color: c.textPrimary)),
          content: AppTextField(controller: ctrl, label: 'Nombre'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Guardar')),
          ],
        );
      },
    );
    if (ok == true) {
      try {
        await ref.read(deviceRepositoryProvider).rename(id, ctrl.text.trim());
        ref.invalidate(devicesProvider);
        ref.invalidate(deviceProvider(id));
      } catch (e) {
        if (context.mounted) AppFeedback.failure(context, e);
      }
    }
  }

  static Future<bool> unbind(BuildContext context, WidgetRef ref, String id) async {
    final ok = await AppFeedback.confirm(
      context,
      title: 'Desvincular incubadora',
      message: 'Dejarás de controlar este dispositivo. ¿Continuar?',
      confirmLabel: 'Desvincular',
      destructive: true,
    );
    if (ok) {
      try {
        await ref.read(deviceRepositoryProvider).unbind(id);
        ref.invalidate(devicesProvider);
        return true;
      } catch (e) {
        if (context.mounted) AppFeedback.failure(context, e);
      }
    }
    return false;
  }
}
