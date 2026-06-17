import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../shared/shared.dart';
import '../devices/device_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(alertsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Alertas')),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorStateView(
            message: e.toString(), onRetry: () => ref.invalidate(alertsProvider)),
        data: (alerts) {
          if (alerts.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_off,
              title: 'Sin alertas',
              message: 'Cuando una incubadora salga de rango, lo verás aquí.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(alertsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(AuraSpacing.lg),
              itemCount: alerts.length,
              separatorBuilder: (_, __) => const SizedBox(height: AuraSpacing.md),
              itemBuilder: (_, i) {
                final a = alerts[i];
                return AlertCard(
                  alert: a,
                  onTap: () => context.push('/device/${a.deviceId}'),
                  onResolve: a.isActive
                      ? () async {
                          try {
                            await ref.read(alertRepositoryProvider).resolve(a.id);
                            ref.invalidate(alertsProvider);
                            if (context.mounted) {
                              AppFeedback.snack(context, 'Alerta marcada como resuelta.');
                            }
                          } catch (e) {
                            if (context.mounted) AppFeedback.failure(context, e);
                          }
                        }
                      : null,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
