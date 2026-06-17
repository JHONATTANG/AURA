import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/shared.dart';
import '../devices/device_providers.dart';

class EventLogScreen extends ConsumerWidget {
  final String deviceId;
  const EventLogScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(deviceEventsProvider(deviceId));
    return Scaffold(
      appBar: AppBar(title: const Text('Log de eventos')),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorStateView(
            message: e.toString(),
            onRetry: () => ref.invalidate(deviceEventsProvider(deviceId))),
        data: (events) {
          if (events.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long,
              title: 'Sin eventos registrados aún',
              message: 'Cuando tu incubadora opere, verás aquí sus acciones automáticas.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AuraSpacing.lg),
            itemCount: events.length,
            separatorBuilder: (_, __) =>
                Divider(color: context.colors.border, height: 1),
            itemBuilder: (_, i) => EventRow(event: events[i]),
          );
        },
      ),
    );
  }
}
